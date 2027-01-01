#if os(macOS)
import AppKit
import ScreenCaptureKit
import VideoToolbox

enum LabError: Error { case capture, codec, network }

final class Capture: NSObject, SCStreamOutput, SCStreamDelegate {
    private var stream: SCStream?
    private var encoder: VTCompressionSession?
    private let codecQueue = DispatchQueue(label: "lab.video.encoder")
    private var busy = false
    private var stopped = false
    private(set) var received = 0
    private(set) var skipped = 0
    var output: (Data) -> Void = { _ in }
    var failed: () -> Void = {}

    @MainActor func start(windowID: CGWindowID) async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        guard !stopped, let target = content.windows.first(where: {
            $0.windowID == windowID && $0.owningApplication?.processID == ProcessInfo.processInfo.processIdentifier
        }) else { throw LabError.capture }
        try prepareEncoder()
        let cfg = SCStreamConfiguration()
        cfg.width = 1920
        cfg.height = 1080
        cfg.minimumFrameInterval = CMTime(value: 1, timescale: 30)
        cfg.queueDepth = 3
        cfg.showsCursor = false
        cfg.capturesAudio = false
        cfg.pixelFormat = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
        let sc = SCStream(filter: SCContentFilter(desktopIndependentWindow: target),
                          configuration: cfg, delegate: self)
        stream = sc
        try sc.addStreamOutput(self, type: .screen, sampleHandlerQueue: .main)
        try await sc.startCapture()
        if stopped { try? await sc.stopCapture() }
    }

    func prepareEncoder() throws {
        var session: VTCompressionSession?
        guard VTCompressionSessionCreate(allocator: nil, width: 1920, height: 1080,
            codecType: kCMVideoCodecType_H264, encoderSpecification: nil,
            imageBufferAttributes: nil, compressedDataAllocator: nil, outputCallback: nil,
            refcon: nil, compressionSessionOut: &session) == noErr, let session else { throw LabError.codec }
        encoder = session
        let settings: [CFString: Any] = [
            kVTCompressionPropertyKey_RealTime: true,
            // Only one buffer may be in flight. Never wait for a future input.
            kVTCompressionPropertyKey_MaxFrameDelayCount: 0,
            kVTCompressionPropertyKey_AllowFrameReordering: false,
            kVTCompressionPropertyKey_MaxKeyFrameInterval: 1,
            kVTCompressionPropertyKey_ExpectedFrameRate: 30,
            kVTCompressionPropertyKey_AverageBitRate: 12_000_000
        ]
        guard VTSessionSetProperties(session, propertyDictionary: settings as CFDictionary) == noErr,
              VTCompressionSessionPrepareToEncodeFrames(session) == noErr else { throw LabError.codec }
    }

    func stop() {
        stopped = true
        if let stream {
            try? stream.removeStreamOutput(self, type: .screen)
            stream.stopCapture(completionHandler: nil)
        }
        stream = nil
        if let encoder { codecQueue.async { VTCompressionSessionInvalidate(encoder) } }
        encoder = nil
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        DispatchQueue.main.async { [weak self] in self?.failed() }
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sample: CMSampleBuffer, of type: SCStreamOutputType) {
        guard !stopped, let image = sample.imageBuffer,
              let rows = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: false)
                as? [[SCStreamFrameInfo: Any]], let status = rows.first?[.status] as? Int,
              status == SCFrameStatus.complete.rawValue else { return }
        encode(image, at: sample.presentationTimeStamp)
    }

    func encode(_ image: CVPixelBuffer, at time: CMTime) {
        guard !stopped, let encoder else { return }
        received += 1
        if busy { skipped += 1; return }
        busy = true
        codecQueue.async { [weak self] in
            let rc = VTCompressionSessionEncodeFrame(encoder, imageBuffer: image,
                presentationTimeStamp: time, duration: CMTime(value: 1, timescale: 30),
                frameProperties: nil, infoFlagsOut: nil) { [weak self] code, flags, encoded in
                    let packet = encoded.flatMap(Capture.packet)
                    DispatchQueue.main.async {
                        guard let self, !self.stopped else { return }
                        self.busy = false
                        if flags.contains(.frameDropped) { self.skipped += 1; return }
                        guard code == noErr, let packet else { self.failed(); return }
                        self.output(packet)
                    }
                }
            // Software encoders can buffer even when MaxFrameDelayCount is zero.
            // Drain the only outstanding frame before accepting another.
            if rc != noErr || VTCompressionSessionCompleteFrames(encoder, untilPresentationTimeStamp: .invalid) != noErr {
                DispatchQueue.main.async { [weak self] in
                    guard let self, !self.stopped else { return }
                    self.failed()
                }
            }
        }
    }

    private static func packet(_ sample: CMSampleBuffer) -> Data? {
        guard let desc = sample.formatDescription, let block = sample.dataBuffer else { return nil }
        var header = Data()
        var config = Data()
        for index in 0...1 {
            var ptr: UnsafePointer<UInt8>?
            var length = 0
            var nalLength: Int32 = 0
            guard CMVideoFormatDescriptionGetH264ParameterSetAtIndex(desc, parameterSetIndex: index,
                parameterSetPointerOut: &ptr, parameterSetSizeOut: &length,
                parameterSetCountOut: nil, nalUnitHeaderLengthOut: &nalLength) == noErr,
                nalLength == 4, let ptr, (1...4096).contains(length) else { return nil }
            header.put(UInt32(length))
            config.append(ptr, count: length)
        }
        let size = CMBlockBufferGetDataLength(block)
        guard size > 0, size+header.count+config.count <= Kind.frame.maxBytes else { return nil }
        var frame = Data(count: size)
        let rc = frame.withUnsafeMutableBytes { raw in
            CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: size, destination: raw.baseAddress!)
        }
        guard rc == noErr else { return nil }
        return header+config+frame
    }
}
#endif
