#if os(macOS) && LAB_TEST
import Foundation
import Network
import VideoToolbox
import ScreenCaptureKit
import AVFoundation

private struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ message: String) { description = message }
}

private func check(_ value: Bool, _ label: String) throws {
    if !value { throw Failure(label) }
}

@MainActor private func waitFor(_ label: String, timeout: Double = 6, until: () -> Bool) async throws {
    let deadline = ProcessInfo.processInfo.systemUptime + timeout
    while !until() {
        try check(ProcessInfo.processInfo.systemUptime < deadline, "timeout: " + label)
        try await Task.sleep(nanoseconds: 5_000_000)
    }
}

@MainActor private func encode(_ count: Int) async throws -> [Data] {
    let encoder = Capture()
    defer { encoder.stop() }
    var frames: [Data] = []
    var failed = false
    encoder.output = { frames.append($0) }
    encoder.failed = { _ in failed = true }
    try encoder.prepareEncoder()
    for frame in 0..<count {
        var result: CVPixelBuffer?
        let rc = CVPixelBufferCreate(nil, 1920, 1080,
            kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, nil, &result)
        guard rc == kCVReturnSuccess, let image = result else { throw Failure("pixel buffer") }
        try check(CVPixelBufferLockBaseAddress(image, []) == kCVReturnSuccess, "lock pixels")
        for plane in 0...1 {
            let base = CVPixelBufferGetBaseAddressOfPlane(image, plane)!
            let bytes = CVPixelBufferGetHeightOfPlane(image, plane) * CVPixelBufferGetBytesPerRowOfPlane(image, plane)
            memset(base, plane == 1 ? 128 : (frame.isMultiple(of: 2) ? 48 : 192), bytes)
        }
        CVPixelBufferUnlockBaseAddress(image, [])
        encoder.encode(image, at: CMTime(value: Int64(frame), timescale: 30))
        try await waitFor("VT encode frame \(frame)") { failed || encoder.skipped != 0 || frames.count == frame+1 }
        try check(encoder.skipped == 0, "encoder dropped synthetic frame")
        try check(!failed, "VT encode result")
    }
    try check(encoder.received == count && encoder.skipped == 0, "encoder drops")
    return frames
}

private func decode(_ frames: [Data]) throws {
    let video = Video()
    var decoder: VTDecompressionSession?
    defer { if let decoder { VTDecompressionSessionInvalidate(decoder) } }
    for (index, frame) in frames.enumerated() {
        guard let sample = video.unpack(frame), let format = sample.formatDescription else {
            throw Failure("reassemble AVCC")
        }
        if decoder == nil {
            let attr = [kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange] as CFDictionary
            let rc = VTDecompressionSessionCreate(allocator: nil, formatDescription: format,
                decoderSpecification: nil, imageBufferAttributes: attr,
                outputCallback: nil, decompressionSessionOut: &decoder)
            try check(rc == noErr, "create decoder")
        }
        guard let decoder else { throw Failure("missing decoder") }
        var output: CVPixelBuffer?
        let rc = VTDecompressionSessionDecodeFrame(decoder, sampleBuffer: sample, flags: [],
                                                   infoFlagsOut: nil) { status, _, image, _, _ in
            if status == noErr { output = image }
        }
        try check(rc == noErr, "decode frame")
        VTDecompressionSessionWaitForAsynchronousFrames(decoder)
        guard let image = output else { throw Failure("no decoded pixels") }
        try check(CVPixelBufferGetWidth(image) == 1920 && CVPixelBufferGetHeight(image) == 1080, "dimensions")
        try check(CVPixelBufferLockBaseAddress(image, .readOnly) == kCVReturnSuccess, "lock output")
        let y = CVPixelBufferGetBaseAddressOfPlane(image, 0)!.load(as: UInt8.self)
        CVPixelBufferUnlockBaseAddress(image, .readOnly)
        try check(abs(Int(y) - (index.isMultiple(of: 2) ? 48 : 192)) < 12, "decoded luma")
    }
    try check(video.unpack(Data(frames[0].dropLast())) == nil, "truncated frame")
    try check(video.unpack(Data(repeating: 0, count: Kind.frame.maxBytes+1)) == nil, "oversize frame")
    try check(video.enqueue(frames[0]) && video.frames == 1, "display layer enqueue")
    video.clear()
    try check(video.frames == 0 && video.last == 0, "clear display")
}

@MainActor private final class Loopback {
    let listener: NWListener
    let host = Host()
    var phone: Link?
    var accepted = false
    var sawTLSRefusal = false
    var listening = false
    var inbound: [Kind] = []
    var pictures: [Data] = []

    init(wrongKey: Bool = false, lifetime: Double = 60, model: Phone? = nil) async throws {
        guard let invite = Invite.make(), let other = Invite.make() else { throw Failure("random key") }
        guard let port = NWEndpoint.Port(rawValue: UInt16.random(in: 49152...65535)) else {
            throw Failure("invalid fixture port")
        }
        let config = invite.loopbackParameters(bind: port)
        listener = try NWListener(using: config)
        listener.newConnectionHandler = { [weak self] connection in
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.accepted else { connection.cancel(); return }
                self.accepted = true
                print("fixture peer accepted")
                self.host.acceptFixture(Link(connection), lifetime: lifetime)
            }
        }
        listener.stateUpdateHandler = { [weak self] state in
            switch state {
            case .failed(let error): print("fixture listener error", error)
            case .ready: DispatchQueue.main.async { [weak self] in self?.listening = true }
            default: break
            }
        }
        listener.start(queue: .main)
        try await waitFor("loopback listener") { self.listening }
        guard listener.port == port else { throw Failure("listener port mismatch") }
        let client = Invite(name: invite.name, key: wrongKey ? other.key : invite.key).loopbackParameters()
        let peer = Link(NWConnection(host: .ipv4(.loopback), port: port, using: client))
        peer.isHost = false
        peer.diagnostic = { [weak self] state in
            switch state {
            case .failed(let error), .waiting(let error):
                if case .tls = error { self?.sawTLSRefusal = true }
                print("fixture client error", error)
            case .ready: print("fixture client ready")
            default: break
            }
        }
        phone = peer
        if let model {
            model.connectFixture(peer)
            return
        }
        peer.ready = { [weak peer] in peer?.send(.hello, Data("123456".utf8)) }
        peer.message = { [weak self] type, data in
            self?.inbound.append(type)
            if type == .frame { self?.pictures.append(data) }
        }
        peer.start()
    }

    func close() {
        host.stop("Test finished")
        phone?.close()
        listener.cancel()
    }
    func paired() async throws {
        try await waitFor("authenticated hello") { self.host.code == "123456" }
        try check(!host.streaming && !host.allowed && inbound.isEmpty, "pre-consent")
    }
}

@main
struct AppleSmoke {
    @MainActor static func main() async {
        setbuf(stdout, nil)
        var failures = 0
        func test(_ name: String, _ body: @MainActor () async throws -> Void) async {
            do { try await body(); print("PASS", name) }
            catch { print("FAIL", name, error); failures += 1 }
        }
        var frames: [Data] = []
        await test("invite + integer framing") {
            guard let invite = Invite.make() else { throw Failure("invite") }
            try check(Invite.parse(invite.qr)?.key == invite.key, "QR round-trip")
            try check(Invite.parse("lab1|invalid|bad") == nil && Invite.parse(invite.qr+"|extra") == nil, "bad QR")
            var bytes = Data()
            bytes.put(0x01020304)
            try check(bytes == Data([1,2,3,4]) && bytes.number(0) == 0x01020304, "network byte order")
        }
        await test("VideoToolbox encode + decode, luma, AVCC and enqueue") {
            let refusal = SCStreamError.Code.userDeclined.rawValue
            let denied = NSError(domain: SCStreamError.errorDomain, code: refusal,
                                 userInfo: [NSLocalizedDescriptionKey: "PRIVATE"])
            let other = NSError(domain: "PRIVATE", code: refusal)
            let message = CaptureStage.lookup.summary(denied)
            try check(message.contains("Screen Recording denied") && !message.contains("PRIVATE"), "capture denial")
            let generic = CaptureStage.start.summary(other)
            try check(generic.contains("Stream start") && !generic.contains("PRIVATE") &&
                      !generic.contains("denied"), "capture error domain")
            try check(CaptureStage.lookup.summary(LabError.windowMissing).contains("Dummy window") &&
                      CaptureStage.encoder.summary(LabError.codec).contains("H.264"), "capture stages")
            let start = ProcessInfo.processInfo.systemUptime
            frames = try await encode(30)
            try decode(frames)
            print("Synthetic frames", frames.count, "total bytes", frames.reduce(0) { $0+$1.count },
                  "serial seconds", ProcessInfo.processInfo.systemUptime-start)
        }
        await test("TLS authenticated loopback and denied tap") {
            let pair = try await Loopback()
            defer { pair.close() }
            try await pair.paired()
            pair.phone?.send(.tap, Data([1]))
            try await waitFor("denied tap closes") { pair.phone?.closed == true }
            try check(pair.host.fixtureValue == 0 && !pair.host.streaming, "denied tap")
        }
        await test("wrong PSK cannot authorize") {
            let pair = try await Loopback(wrongKey: true)
            defer { pair.close() }
            try await waitFor("TLS refusal") { pair.phone?.closed == true }
            try check(pair.accepted && pair.sawTLSRefusal && pair.host.code.isEmpty && !pair.host.streaming && pair.inbound.isEmpty, "PSK")
        }
        await test("expired invite cannot authorize") {
            let pair = try await Loopback(lifetime: -1)
            defer { pair.close() }
            try await waitFor("expired invite") { pair.phone?.closed == true }
            try check(pair.accepted && pair.host.code.isEmpty && pair.inbound.isEmpty, "expiration")
        }
        await test("one frame over TLS, explicit dummy input and revoke") {
            guard let picture = frames.first else { throw Failure("no encoded fixture") }
            let pair = try await Loopback()
            defer { pair.close() }
            try await pair.paired()
            let host = pair.host
            host.enqueueFixture(picture)
            try check(!host.streaming && !host.allowed, "pre-approval")
            host.approve()
            try await waitFor("view-only") { pair.inbound == [.view] }
            try check(!host.allowed, "control enabled early")
            host.enqueueFixture(picture)
            try await waitFor("frame delivery") { !pair.pictures.isEmpty }
            try check(pair.pictures == [picture], "wrong frame")
            host.changeControl()
            try await waitFor("control lease") { pair.inbound.last == .control }
            pair.phone?.send(.tap, Data([1]))
            try await waitFor("counter") { host.fixtureValue == 1 }
            host.changeControl()
            try check(!host.allowed && !host.streaming && host.code.isEmpty && host.video.frames == 0, "revoke")
            try await waitFor("peer disconnect") { pair.phone?.closed == true }
            pair.phone?.send(.tap, Data([1]))
            try check(host.fixtureValue == 1, "tap after revoke")
        }
        await test("stop during code comparison clears the Phone model") {
            let model = Phone()
            let pair = try await Loopback(model: model)
            defer { pair.close() }
            try await waitFor("pairing code") { !pair.host.code.isEmpty }
            try check(model.active && model.status.hasSuffix(pair.host.code), "wrong pairing code")
            try check(!model.permitted && !model.enabled && model.video.frames == 0, "early permission")
            pair.host.stop("Owner cancelled")
            try await waitFor("cancel reaches phone") { !model.active }
            try check(pair.host.code.isEmpty && !pair.host.streaming && !model.permitted, "cancel")
        }
        await test("Phone view, opt-in, stale video and cleanup on both peers") {
            guard let picture = frames.first else { throw Failure("no encoded fixture") }
            let model = Phone()
            let pair = try await Loopback(model: model)
            defer { pair.close() }
            let host = pair.host
            try await waitFor("pairing code") { !host.code.isEmpty }
            host.enqueueFixture(picture)
            host.approve()
            try await waitFor("view-only on Phone") { model.status == "View only" }
            try check(!model.permitted && !model.enabled && model.video.frames == 0, "view-only")
            host.enqueueFixture(picture)
            try await waitFor("Phone enqueued frame") { model.video.frames == 1 }
            host.changeControl()
            try await waitFor("Phone permit") { model.permitted }
            try check(!model.enabled, "auto-enabled")
            model.tap()
            model.enabled = true
            // Keep TLS alive but withhold further frames to exercise the stale timer.
            try await waitFor("Phone stale frame cutoff") { !model.active }
            try check(model.status == "Stale or failed video" && !model.permitted && !model.enabled &&
                      model.video.frames == 0 && model.stats.isEmpty, "Phone cleanup")
            try await waitFor("host disconnect") { !host.streaming && !host.allowed }
            try check(host.fixtureValue == 0 && host.code.isEmpty, "tap without opt-in or stale host")
        }
        if failures != 0 { exit(1) }
    }
}
#endif
