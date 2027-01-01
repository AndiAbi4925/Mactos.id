#if os(iOS) || LAB_TEST
import SwiftUI
import Network
import AVFoundation

#if os(iOS)
import VisionKit

struct Scan: UIViewControllerRepresentable {
    let found: (String) -> Void
    final class Delegate: NSObject, DataScannerViewControllerDelegate {
        let found: (String) -> Void
        init(_ action: @escaping (String) -> Void) { found = action }
        func dataScanner(_ scanner: DataScannerViewController, didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            for item in addedItems {
                if case .barcode(let code) = item, let value = code.payloadStringValue {
                    found(value)
                    return
                }
            }
        }
    }
    func makeCoordinator() -> Delegate { Delegate(found) }
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(recognizedDataTypes: [.barcode(symbologies: [.qr])])
        scanner.delegate = context.coordinator
        DispatchQueue.main.async {
            do { try scanner.startScanning() } catch { found("") }
        }
        return scanner
    }
    func updateUIViewController(_ controller: DataScannerViewController, context: Context) {}
    static func dismantleUIViewController(_ controller: DataScannerViewController, coordinator: Delegate) {
        controller.stopScanning()
    }
}

#endif

final class Phone: ObservableObject {
    let video = Video()
    @Published var status = "Not connected"
    @Published var active = false
    @Published var permitted = false
    @Published var enabled = false
    @Published var scanning = false
    @Published var stats = ""
    private var link: Link?
    private var viewing = false
    private var timer: Timer?
    private var deadline = 0.0
    private var lastTap = 0.0
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    func open(_ text: String) {
        guard scanning, !active else { return }
        scanning = false
        guard let invite = Invite.parse(text) else { status = "Check camera permission and QR"; return }
        status = "Connecting over local Wi-Fi"
        let endpoint = NWEndpoint.service(name: invite.name, type: Invite.service, domain: "local.", interface: nil)
        let peer = Link(NWConnection(to: endpoint, using: invite.parameters()))
        connect(peer)
    }

    #if LAB_TEST
    func connectFixture(_ peer: Link) { connect(peer) }
    #endif

    private func connect(_ peer: Link) {
        active = true
        link = peer
        deadline = now+60
        peer.ready = { [weak self, weak peer] in
            let code = String(Int.random(in: 100000...999999))
            self?.status = "Match on Mac • \(code)"
            peer?.send(.hello, Data(code.utf8))
        }
        peer.ended = { [weak self] in self?.stop("Disconnected • scan a new invite") }
        peer.message = { [weak self] type, data in
            guard let self else { return }
            switch type {
            case .view where !self.viewing && data == Data([0]):
                self.viewing = true
                self.deadline = self.now + 3
                self.status = "View only"
            case .frame where self.viewing:
                guard self.video.enqueue(data) else { self.stop("Decode error"); return }
            case .control where self.viewing && !self.permitted && data == Data([1]):
                self.permitted = true
            default: self.stop("Protocol mismatch")
            }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self else { return }
            let v = self.video
            if v.frames == 0 {
                if self.now > self.deadline { self.stop("Timed out") }
                return
            }
            guard self.now-v.last < 1, v.layer.sampleBufferRenderer.status != .failed else {
                self.stop("Stale or failed video"); return
            }
            self.stats = String(format: "%d queued • %.1f fps", v.frames, Double(v.frames)/max(0.25,self.now-v.start))
        }
        peer.start()
    }

    func tap() {
        guard viewing, permitted, enabled, now-video.last < 0.5,
              video.layer.sampleBufferRenderer.status == .rendering, now-lastTap >= 0.3 else { return }
        lastTap = now
        link?.send(.tap, Data([1]))
    }

    func stop(_ reason: String) {
        active = false
        enabled = false
        permitted = false
        viewing = false
        link?.ended = {}
        link?.close()
        link = nil
        timer?.invalidate()
        video.clear()
        status = reason
        stats = ""
    }
}

#if os(iOS)
@main struct RemoteLabPhone: App {
    @StateObject var phone = Phone()
    @Environment(\.scenePhase) var phase
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 14) {
                Text(phone.enabled ? "Dummy control" : phone.status).bold()
                Preview(layer: phone.video.layer).aspectRatio(16/9, contentMode: .fit)
                Text(phone.stats).monospacedDigit()
                if phone.active {
                    if phone.permitted {
                        Toggle("Enable dummy control", isOn: $phone.enabled)
                        Button("Increment dummy counter") { phone.tap() }.disabled(!phone.enabled)
                    }
                    Button("Disconnect") { phone.stop("Disconnected") }
                } else {
                    Button("Scan private invite") {
                        if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
                            phone.scanning = true
                        } else { phone.status = "Camera scanner unavailable" }
                    }
                }
            }.padding().sheet(isPresented: $phone.scanning) {
                Scan { phone.open($0) }.ignoresSafeArea()
            }.onChange(of: phase) { _, state in
                if state != .active && phone.active { phone.stop("Inactive") }
            }
        }
    }
}
#endif
#endif
