#if os(macOS)
import SwiftUI
import Network
import CoreImage.CIFilterBuiltins
import AVFoundation

final class Counter: ObservableObject {
    @Published var value = 0
}
struct Fixture: View {
    @ObservedObject var counter: Counter
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0/30)) { tick in
            VStack(spacing: 24) {
                Text("LOCAL TEST • DUMMY ONLY")
                Text("\(counter.value)").font(.system(size: 110, weight: .heavy))
                Text(String(format: "%.3f", tick.date.timeIntervalSince1970)).monospacedDigit()
                ProgressView(value: tick.date.timeIntervalSince1970.truncatingRemainder(dividingBy: 2)/2)
                    .frame(width: 600)
            }.frame(width: 960, height: 540)
                .background(counter.value.isMultiple(of: 2) ? Color.blue : Color.indigo).foregroundStyle(.white)
        }
    }
}

final class Host: NSObject, ObservableObject, NSWindowDelegate {
    @Published var status = "Stopped"
    @Published var qr: NSImage?
    @Published var code = ""
    @Published var streaming = false
    @Published var allowed = false
    @Published var available = false
    @Published var metrics = ""
    @Published var busy = false
    let video = Video()
    private let counter = Counter()
    private var window: NSWindow?
    private var capture: Capture?
    private var listener: NWListener?
    private var link: Link?
    private var sending = false
    private var skipped = 0
    private var expires = 0.0
    private var firstFrameDeadline = 0.0
    private var lastTap = 0.0
    private var timer: Timer?
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    @MainActor func preview() async {
        guard !busy else { return }
        busy = true
        status = "Starting • allow Screen Recording if prompted"
        let controls = NSApp.keyWindow
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 960, height: 540),
                         styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.isReleasedWhenClosed = false
        w.title = "Dummy • local capture"
        w.contentView = NSHostingView(rootView: Fixture(counter: counter))
        w.delegate = self
        window = w
        if let bounds = (controls?.screen ?? NSScreen.main)?.visibleFrame {
            w.setFrameTopLeftPoint(NSPoint(x: bounds.minX + 12, y: bounds.maxY - 12))
        } else {
            w.center()
        }
        w.orderFront(nil)
        w.displayIfNeeded()
        controls?.orderFront(nil)
        guard let id = CGWindowID(exactly: w.windowNumber), id != 0 else {
            stop("Dummy window unavailable • retry local preview")
            return
        }
        let cap = Capture()
        capture = cap
        cap.failed = { [weak self, weak cap] reason in
            guard let self, let cap, self.capture === cap else { return }
            self.stop(reason)
        }
        cap.output = { [weak self, weak cap] data in
            guard let self, let cap, self.capture === cap else { return }
            self.frame(data)
        }
        do {
            try await cap.start(windowID: id)
            guard capture === cap else { return }
            status = "Waiting for first dummy frame"
            firstFrameDeadline = now+5
            startTimer()
        } catch {
            if capture === cap { stop(cap.stage.summary(error)) }
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.tick() }
    }

    private func tick() {
        if video.frames == 0 && now > firstFrameDeadline { stop("No first frame"); return }
        if expires != 0 && now >= expires { stop("Invite expired"); return }
        guard let capture else { return }
        if video.layer.sampleBufferRenderer.status == .failed || (available && video.frames > 0 && now-video.last > 2) {
            stop("Stale preview • stopped")
            return
        }
        if !available && video.frames > 0 && now-video.last < 0.5 {
            available = true
            status = "Local preview • dummy window"
        }
        metrics = "Capture \(capture.received) • encoder skips \(capture.skipped) • queued \(video.frames) • network skips \(skipped)"
    }

    private func frame(_ data: Data) {
        guard video.enqueue(data) else { stop("Preview error"); return }
        guard let link, streaming else { return }
        guard !sending else { skipped += 1; return }
        sending = true
        link.send(.frame, data) { [weak self] in self?.sending = false }
    }

    func invite() {
        guard available, video.frames > 0, now-video.last < 0.5, listener == nil, link == nil, let invite = Invite.make() else { return }
        do {
            let l = try NWListener(using: invite.parameters(), on: .any)
            listener = l
            expires = now+60
            l.service = NWListener.Service(name: invite.name, type: Invite.service)
            l.stateUpdateHandler = { [weak self, weak l] state in
                guard let self, let l, self.listener === l else { return }
                if case .failed = state { self.stop("Listener failed") }
            }
            l.newConnectionHandler = { [weak self, weak l] peer in
                guard let self, let l, self.listener === l, self.link == nil,
                      self.now < self.expires else { peer.cancel(); return }
                self.listener = nil
                l.cancel()
                self.qr = nil
                self.accept(Link(peer))
            }
            l.start(queue: .main)
            let filter = CIFilter.qrCodeGenerator()
            filter.message = Data(invite.qr.utf8)
            guard let image = filter.outputImage?.transformed(by: .init(scaleX: 6, y: 6)) else {
                stop("QR unavailable"); return
            }
            let rep = NSCIImageRep(ciImage: image)
            let result = NSImage(size: rep.size)
            result.addRepresentation(rep)
            qr = result
            status = "Private invite • 60 seconds • one device"
        } catch { stop("LAN unavailable") }
    }

    private func accept(_ connection: Link) {
        link = connection
        status = "Authenticating"
        connection.ended = { [weak self] in self?.stop("Disconnected") }
        connection.message = { [weak self] type, data in
            guard let self else { return }
            if type == .hello, self.code.isEmpty, !self.streaming, data.count == 6,
               data.allSatisfy({ (48...57).contains($0) }), self.now < self.expires {
                self.code = String(decoding: data, as: UTF8.self)
                self.status = "Compare this code with the iPhone"
            } else if type == .tap, data == Data([1]), self.streaming, self.allowed,
                      self.now-self.video.last < 0.5, self.now-self.lastTap >= 0.2 {
                self.counter.value += 1
                self.lastTap = self.now
            } else { self.stop("Invalid or unauthorized message") }
        }
        connection.start()
    }

    #if LAB_TEST
    // No listener or screen capture here. Only the CI executable defines LAB_TEST.
    func acceptFixture(_ peer: Link, lifetime: TimeInterval = 60) {
        expires = now + lifetime
        accept(peer)
    }
    var fixtureValue: Int { counter.value }
    func enqueueFixture(_ data: Data) { frame(data) }
    #endif

    func approve() {
        guard let link, !code.isEmpty, now < expires, !streaming, now-video.last < 0.5 else { return }
        expires = 0
        streaming = true
        status = "SHARING • iPhone \(code) • view only"
        link.send(.view)
    }

    func changeControl() {
        guard streaming, let link else { return }
        if allowed { stop("Control revoked • re-pair to continue"); return }
        allowed = true
        status = "SHARING • iPhone \(code) • dummy input permitted"
        link.send(.control, Data([1]))
    }

    func windowWillClose(_ notification: Notification) { stop("Dummy closed") }

    func stop(_ reason: String) {
        allowed = false
        streaming = false
        available = false
        busy = false
        expires = 0
        timer?.invalidate()
        listener?.cancel()
        listener = nil
        link?.ended = {}
        link?.close()
        link = nil
        capture?.stop()
        capture = nil
        window?.delegate = nil
        window?.close()
        window = nil
        qr = nil
        code = ""
        video.clear()
        sending = false
        skipped = 0
        metrics = ""
        status = reason
    }
}

#if !LAB_TEST
@main struct RemoteLabHost: App {
    @StateObject var host = Host()
    var body: some Scene {
        Window("Remote Lab • Mac", id: "lab") {
            VStack(spacing: 12) {
                HStack {
                    Text(host.status).bold()
                    Spacer()
                    Button("Stop Sharing / Revoke") { host.stop("Stopped") }.disabled(!host.busy)
                }
                Preview(layer: host.video.layer).frame(width: 480, height: 270)
                Text(host.metrics).monospacedDigit()
                if !host.busy {
                    Button("Capture my dummy window") { Task { await host.preview() } }
                } else if let qr = host.qr {
                    Image(nsImage: qr).interpolation(.none).resizable().frame(width: 210, height: 210)
                        .padding(10).background(.white)
                } else if host.streaming {
                    Button(host.allowed ? "Revoke control and end" : "Permit dummy counter only") { host.changeControl() }
                } else if !host.code.isEmpty {
                    Text(host.code).font(.title.monospacedDigit())
                    Button("Codes match • share dummy window") { host.approve() }
                } else if host.available {
                    Button("Invite one iPhone on Wi-Fi") { host.invite() }
                }
            }.padding().frame(minWidth: 580, minHeight: 420)
                .onDisappear { host.stop("Stopped") }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.willSleepNotification)) { _ in host.stop("Sleep") }
                .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.sessionDidResignActiveNotification)) { _ in host.stop("Inactive") }
        }
    }
}
#endif
#endif
