#if os(macOS) && LAB_TEST
import Foundation
import Network
import VideoToolbox
import AVFoundation

private struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ message: String) { description = message }
}

private func check(_ value: Bool, _ label: String) throws {
    if !value { throw Failure(label) }
}

private func waitFor(_ label: String, timeout: Double = 6, until: () -> Bool) throws {
    let deadline = ProcessInfo.processInfo.systemUptime + timeout
    while !until() {
        try check(ProcessInfo.processInfo.systemUptime < deadline, "timeout: " + label)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.005))
    }
}

private func encode(_ count: Int) throws -> [Data] {
    let encoder = Capture()
    defer { encoder.stop() }
    var frames: [Data] = []
    var failed = false
    encoder.output = { frames.append($0) }
    encoder.failed = { failed = true }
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
        try waitFor("VT encode") { failed || frames.count == frame+1 }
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

private final class Loopback {
    let listener: NWListener
    let host = Host()
    var phone: Link?
    var accepted = false
    var inbound: [Kind] = []
    var pictures: [Data] = []

    init(wrongKey: Bool = false, lifetime: Double = 60) throws {
        guard let invite = Invite.make(), let other = Invite.make() else { throw Failure("random key") }
        let config = invite.parameters()
        config.requiredInterfaceType = .loopback
        config.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
        listener = try NWListener(using: config)
        listener.newConnectionHandler = { [weak self] connection in
            guard let self, !self.accepted else { connection.cancel(); return }
            self.accepted = true
            self.host.acceptFixture(Link(connection), lifetime: lifetime)
        }
        listener.start(queue: .main)
        try waitFor("loopback listener") { self.listener.port != nil }
        guard let port = listener.port else { throw Failure("no port") }
        let client = Invite(name: invite.name, key: wrongKey ? other.key : invite.key).parameters()
        client.requiredInterfaceType = .loopback
        let peer = Link(NWConnection(host: "127.0.0.1", port: port, using: client))
        peer.isHost = false
        phone = peer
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
    func paired() throws {
        try waitFor("authenticated hello") { self.host.code == "123456" }
        try check(!host.streaming && !host.allowed && inbound.isEmpty, "pre-consent")
    }
}

@main
struct AppleSmoke {
    static func main() {
        var failures = 0
        func test(_ name: String, _ body: () throws -> Void) {
            do { try body(); print("PASS", name) }
            catch { print("FAIL", name, error); failures += 1 }
        }
        var frames: [Data] = []
        test("invite + integer framing") {
            guard let invite = Invite.make() else { throw Failure("invite") }
            try check(Invite.parse(invite.qr)?.key == invite.key, "QR round-trip")
            try check(Invite.parse("lab1|invalid|bad") == nil && Invite.parse(invite.qr+"|extra") == nil, "bad QR")
            var bytes = Data()
            bytes.put(0x01020304)
            try check(bytes == Data([1,2,3,4]) && bytes.number(0) == 0x01020304, "network byte order")
        }
        test("VideoToolbox encode + decode, luma, AVCC and enqueue") {
            let start = ProcessInfo.processInfo.systemUptime
            frames = try encode(30)
            try decode(frames)
            print("Synthetic frames", frames.count, "total bytes", frames.reduce(0) { $0+$1.count },
                  "serial seconds", ProcessInfo.processInfo.systemUptime-start)
        }
        test("TLS authenticated loopback and denied tap") {
            let pair = try Loopback()
            defer { pair.close() }
            try pair.paired()
            pair.phone?.send(.tap, Data([1]))
            try waitFor("denied tap closes") { pair.phone?.closed == true }
            try check(pair.host.fixtureValue == 0 && !pair.host.streaming, "denied tap")
        }
        test("wrong PSK cannot authorize") {
            let pair = try Loopback(wrongKey: true)
            defer { pair.close() }
            try waitFor("TLS refusal") { pair.phone?.closed == true }
            try check(pair.accepted && pair.host.code.isEmpty && !pair.host.streaming && pair.inbound.isEmpty, "PSK")
        }
        test("expired invite cannot authorize") {
            let pair = try Loopback(lifetime: -1)
            defer { pair.close() }
            try waitFor("expired invite") { pair.phone?.closed == true }
            try check(pair.accepted && pair.host.code.isEmpty && pair.inbound.isEmpty, "expiration")
        }
        test("one frame over TLS, explicit dummy input and revoke") {
            guard let picture = frames.first else { throw Failure("no encoded fixture") }
            let pair = try Loopback()
            defer { pair.close() }
            try pair.paired()
            let host = pair.host
            host.enqueueFixture(picture)
            try check(!host.streaming && !host.allowed, "pre-approval")
            host.approve()
            try waitFor("view-only") { pair.inbound == [.view] }
            try check(!host.allowed, "control enabled early")
            host.enqueueFixture(picture)
            try waitFor("frame delivery") { !pair.pictures.isEmpty }
            try check(pair.pictures == [picture], "wrong frame")
            host.changeControl()
            try waitFor("control lease") { pair.inbound.last == .control }
            pair.phone?.send(.tap, Data([1]))
            try waitFor("counter") { host.fixtureValue == 1 }
            host.changeControl()
            try check(!host.allowed && !host.streaming && host.code.isEmpty && host.video.frames == 0, "revoke")
            try waitFor("peer disconnect") { pair.phone?.closed == true }
            pair.phone?.send(.tap, Data([1]))
            try check(host.fixtureValue == 1, "tap after revoke")
        }
        if failures != 0 { exit(1) }
    }
}
#endif
