import Foundation
import Network
import Security

// All Link state, including callbacks, belongs to the main queue.
struct Invite {
    let name: String
    let key: Data
    static let service = "_mactoslab._tcp"
    var qr: String { "lab1|\(name)|\(key.base64EncodedString())" }

    static func make() -> Invite? {
        var bytes = [UInt8](repeating: 0, count: 32)
        guard SecRandomCopyBytes(kSecRandomDefault, 32, &bytes) == errSecSuccess else { return nil }
        return Invite(name: UUID().uuidString, key: Data(bytes))
    }

    static func parse(_ code: String) -> Invite? {
        let p = code.components(separatedBy: "|")
        guard p.count == 3, p[0] == "lab1", UUID(uuidString: p[1]) != nil,
              let key = Data(base64Encoded: p[2]), key.count == 32 else { return nil }
        return Invite(name: p[1], key: key)
    }

    func parameters() -> NWParameters {
        let config = tlsTransport()
        config.requiredInterfaceType = .wifi
        config.acceptLocalOnly = true
        return config
    }

    #if LAB_TEST
    func loopbackParameters(bind port: NWEndpoint.Port? = nil) -> NWParameters {
        // Configure the test address once. Do not stack Wi-Fi and loopback requirements.
        let config = tlsTransport()
        if let port {
            config.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: port)
        }
        return config
    }
    #endif

    private func tlsTransport() -> NWParameters {
        let tls = NWProtocolTLS.Options()
        let options = tls.securityProtocolOptions
        let secret = key.withUnsafeBytes { DispatchData(bytes: $0) }
        let identity = Data(name.utf8).withUnsafeBytes { DispatchData(bytes: $0) }
        sec_protocol_options_add_pre_shared_key(options, secret as __DispatchData, identity as __DispatchData)
        sec_protocol_options_set_min_tls_protocol_version(options, .TLSv12)
        sec_protocol_options_set_max_tls_protocol_version(options, .TLSv12)
        sec_protocol_options_append_tls_ciphersuite(options,
            tls_ciphersuite_t(rawValue: UInt16(TLS_PSK_WITH_AES_128_GCM_SHA256))!)
        // Reject certificate authentication. Only the out-of-band ephemeral PSK is accepted.
        sec_protocol_options_set_verify_block(options, { _, _, complete in complete(false) }, .main)
        let tcp = NWProtocolTCP.Options()
        tcp.noDelay = true
        return NWParameters(tls: tls, tcp: tcp)
    }
}

enum Kind: UInt8 {
    case hello = 1, view, control, tap, frame, heartbeat
    var maxBytes: Int {
        switch self {
        case .frame: return 2_097_152
        case .hello: return 6
        default: return 1
        }
    }
}

extension Data {
    mutating func put(_ n: UInt32) {
        var x = n.bigEndian
        Swift.withUnsafeBytes(of: &x) { append(contentsOf: $0) }
    }
    func number(_ offset: Int) -> UInt32 {
        dropFirst(offset).prefix(4).reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
    }
}

final class Link {
    let conn: NWConnection
    #if LAB_TEST
    var isHost = true
    var diagnostic: (NWConnection.State) -> Void = { _ in }
    #elseif os(macOS)
    private let isHost = true
    #else
    private let isHost = false
    #endif
    private var authenticated = false
    private var tx: UInt32 = 0
    private var rx: UInt32 = 0
    private var lastReceive = ProcessInfo.processInfo.systemUptime
    private var timer: Timer?
    private var bucket = 0
    private var pending = 0
    private(set) var closed = false
    var ready: () -> Void = {}
    var message: (Kind, Data) -> Void = { _,_ in }
    var ended: () -> Void = {}

    init(_ conn: NWConnection) { self.conn = conn }
    func start() {
        conn.stateUpdateHandler = { [weak self] state in
            guard let self, !self.closed else { return }
            #if LAB_TEST
            self.diagnostic(state)
            #endif
            switch state {
            case .ready:
                guard let meta = self.conn.metadata(definition: NWProtocolTLS.definition) as? NWProtocolTLS.Metadata,
                      sec_protocol_metadata_get_negotiated_tls_ciphersuite(meta.securityProtocolMetadata).rawValue ==
                        TLS_PSK_WITH_AES_128_GCM_SHA256 else { self.close(); return }
                self.authenticated = true
                self.lastReceive = ProcessInfo.processInfo.systemUptime
                self.ready()
                self.header()
            case .waiting(let error):
                // A TLS refusal is terminal, even when Network suggests retrying.
                if case .tls = error { self.close() }
                else if self.authenticated { self.close() }
            case .failed, .cancelled: self.close()
            default: break
            }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.bucket = 0
            if ProcessInfo.processInfo.systemUptime - self.lastReceive > 8 {
                self.close()
            } else if self.authenticated {
                self.send(.heartbeat)
            }
        }
        conn.start(queue: .main)
    }

    func close() {
        guard !closed else { return }
        closed = true
        timer?.invalidate()
        conn.cancel()
        ended()
    }

    func send(_ type: Kind, _ data: Data = Data([0]), done: @escaping () -> Void = {}) {
        guard authenticated, !closed, !data.isEmpty, data.count <= type.maxBytes, pending < 8, tx < UInt32.max
        else { close(); return }
        tx += 1
        pending += 1
        var packet = Data([1, type.rawValue])
        packet.put(tx)
        packet.put(UInt32(data.count))
        packet.append(data)
        conn.send(content: packet, completion: .contentProcessed { [weak self] error in
            guard let self, !self.closed else { return }
            self.pending -= 1
            if error != nil { self.close() } else { done() }
        })
    }

    private func read(_ count: Int, _ body: @escaping (Data) -> Void) {
        conn.receive(minimumIncompleteLength: count, maximumLength: count) { [weak self] data, _, fin, error in
            guard let self, !self.closed else { return }
            guard error == nil, !fin, let data, data.count == count else { self.close(); return }
            body(data)
        }
    }

    private func header() {
        read(10) { [weak self] h in
            guard let self else { return }
            self.bucket += 1
            guard h.first == 1, let type = Kind(rawValue: h[h.startIndex+1]),
                  self.bucket <= 100, self.rx < UInt32.max, h.number(2) == self.rx + 1,
                  h.number(6) > 0, h.number(6) <= UInt32(type.maxBytes) else { self.close(); return }
            let allowed: [Kind] = self.isHost ? [.hello, .tap, .heartbeat] : [.frame, .control, .view, .heartbeat]
            guard allowed.contains(type) else { self.close(); return }
            self.rx += 1
            self.read(Int(h.number(6))) { [weak self] payload in
                guard let self else { return }
                self.lastReceive = ProcessInfo.processInfo.systemUptime
                if type != .heartbeat { self.message(type, payload) }
                if !self.closed { self.header() }
            }
        }
    }
}
