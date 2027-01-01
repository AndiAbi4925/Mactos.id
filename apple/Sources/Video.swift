import SwiftUI
import AVFoundation
import CoreMedia

#if os(macOS)
struct Preview: NSViewRepresentable {
    let layer: AVSampleBufferDisplayLayer
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.wantsLayer = true
        view.layer = layer
        return view
    }
    func updateNSView(_ view: NSView, context: Context) {}
}
#else
final class Surface: UIView {
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.sublayers?.first?.frame = bounds
    }
}
struct Preview: UIViewRepresentable {
    let layer: AVSampleBufferDisplayLayer
    func makeUIView(context: Context) -> Surface {
        let view = Surface()
        view.layer.addSublayer(layer)
        return view
    }
    func updateUIView(_ view: Surface, context: Context) {}
}
#endif

// Each frame is a standalone key frame. No inter-frame dependencies after drops.
final class Video {
    let layer = AVSampleBufferDisplayLayer()
    private var parameters = Data()
    private var format: CMVideoFormatDescription?
    private(set) var frames = 0
    private(set) var last = 0.0
    private(set) var start = 0.0
    func clear() {
        layer.sampleBufferRenderer.flush(removingDisplayedImage: true, completionHandler: nil)
        format = nil
        parameters = Data()
        frames = 0
        last = 0
        start = 0
    }

    func enqueue(_ data: Data) -> Bool {
        guard layer.sampleBufferRenderer.status != .failed, let sample = unpack(data) else { return false }
        if !layer.sampleBufferRenderer.isReadyForMoreMediaData { return true }
        layer.sampleBufferRenderer.enqueue(sample)
        last = ProcessInfo.processInfo.systemUptime
        if frames == 0 { start = last }
        frames += 1
        return true
    }

    func unpack(_ data: Data) -> CMSampleBuffer? {
        guard data.count > 8, data.count <= Kind.frame.maxBytes else { return nil }
        let a = Int(data.number(0)), b = Int(data.number(4)), offset = 8+a+b
        guard (1...4096).contains(a), (1...4096).contains(b), offset+4 < data.count else { return nil }
        let config = Data(data.prefix(offset))
        if parameters != config {
            var desc: CMVideoFormatDescription?
            let rc = config.withUnsafeBytes { (raw: UnsafeRawBufferPointer) -> OSStatus in
                let p = raw.baseAddress!.assumingMemoryBound(to: UInt8.self)
                return CMVideoFormatDescriptionCreateFromH264ParameterSets(allocator: nil,
                    parameterSetCount: 2, parameterSetPointers: [p+8, p+8+a],
                    parameterSetSizes: [a,b], nalUnitHeaderLength: 4, formatDescriptionOut: &desc)
            }
            guard rc == noErr, let desc else { return nil }
            let size = CMVideoFormatDescriptionGetDimensions(desc)
            guard size.width == 1920, size.height == 1080 else { return nil }
            format = desc
            parameters = config
        }
        guard let format else { return nil }
        var pos = offset
        var idr = false
        while pos < data.count {
            guard pos+4 < data.count else { return nil }
            let n = Int(data.number(pos))
            guard n > 0, pos+4+n <= data.count else { return nil }
            if data[data.startIndex+pos+4] & 31 == 5 { idr = true }
            pos += 4+n
        }
        guard idr else { return nil }
        var block: CMBlockBuffer?
        let length = data.count-offset
        guard CMBlockBufferCreateWithMemoryBlock(allocator: nil, memoryBlock: nil,
            blockLength: length, blockAllocator: nil, customBlockSource: nil,
            offsetToData: 0, dataLength: length, flags: 0, blockBufferOut: &block) == noErr,
            let block else { return nil }
        let status = data.withUnsafeBytes { raw in
            CMBlockBufferReplaceDataBytes(with: raw.baseAddress!.advanced(by: offset),
                blockBuffer: block, offsetIntoDestination: 0, dataLength: length)
        }
        var sample: CMSampleBuffer?
        guard status == noErr, CMSampleBufferCreateReady(allocator: nil, dataBuffer: block,
            formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 0,
            sampleTimingArray: nil, sampleSizeEntryCount: 1, sampleSizeArray: [length],
            sampleBufferOut: &sample) == noErr, let sample,
            let attachments = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: true)
            else { return nil }
        let dict = unsafeBitCast(CFArrayGetValueAtIndex(attachments, 0), to: CFMutableDictionary.self)
        CFDictionarySetValue(dict, Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
                            Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
        return sample
    }
}
