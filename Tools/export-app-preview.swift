import AVFoundation
import CoreVideo
import Foundation

private struct PreviewError: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

private struct Cues: Decodable {
    let duration: Double
    let tap: [Double]
    let feedback: [Double]
}

private enum PreviewFormat: String {
    case appPreview = "app-preview"
    case searchResults = "search-results"

    var size: CGSize {
        switch self {
        case .appPreview: return CGSize(width: 886, height: 1920)
        case .searchResults: return CGSize(width: 3840, height: 2560)
        }
    }

    var compression: [String: Any] {
        var properties: [String: Any] = [AVVideoExpectedSourceFrameRateKey: 30, AVVideoMaxKeyFrameIntervalKey: 30]
        switch self {
        case .appPreview:
            properties[AVVideoAverageBitRateKey] = 11_000_000
            properties[AVVideoProfileLevelKey] = AVVideoProfileLevelH264High40
        case .searchResults:
            properties[AVVideoAverageBitRateKey] = 24_000_000
        }
        return properties
    }
}

@main
struct ExportAppPreview {
    private static let frameDuration = CMTime(value: 1, timescale: 30)
    private static let bgra = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]

    static func main() async throws {
        let arguments = Array(CommandLine.arguments.dropFirst())
        guard (5...6).contains(arguments.count),
              let format = PreviewFormat(rawValue: arguments.count == 6 ? arguments[5] : "app-preview") else {
            throw PreviewError("Usage: export-app-preview recording.mov cues.json select-menu.m4a feedback.wav output.mp4 [app-preview|search-results]")
        }
        let files = arguments.prefix(5).map { URL(fileURLWithPath: $0) }
        let (recording, timing, select, feedback, destination) = (files[0], files[1], files[2], files[3], files[4])
        let size = format.size
        let asset = AVURLAsset(url: recording)
        let cues = try JSONDecoder().decode(Cues.self, from: Data(contentsOf: timing))
        guard let source = try await asset.loadTracks(withMediaType: .video).first else {
            throw PreviewError("The simulator recording has no video track.")
        }
        let (range, island) = try slateRange(in: asset, track: source)
        guard abs(range.duration.seconds - cues.duration) < 0.25, (15...30).contains(cues.duration) else {
            throw PreviewError("The recording span (\(range.duration.seconds)s) differs from the script (\(cues.duration)s).")
        }
        // Round down to a whole output frame to keep the closing slate out of the preview.
        let span = CMTime(value: Int64((range.duration.seconds * 30).rounded(.down)), timescale: 30)
        let composition = AVMutableComposition()
        guard let video = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw PreviewError("Could not create the video track.")
        }
        try video.insertTimeRange(CMTimeRange(start: range.start, duration: span), of: source, at: .zero)
        let sourceSize = try await source.load(.naturalSize)
        let sourceRect = CGRect(origin: .zero, size: sourceSize)
        var orientation = try await source.load(.preferredTransform)
        if format == .searchResults {
            let bounds = sourceRect.applying(orientation)
            if bounds.height > bounds.width {
                // simctl can store a landscape-right scene in the display's portrait coordinates.
                orientation = orientation.concatenating(CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 0))
            }
        }
        let oriented = sourceRect.applying(orientation)
        guard (oriented.width > oriented.height) == (size.width > size.height) else {
            throw PreviewError("The simulator footage must have the same orientation as the selected format.")
        }
        let scale = max(size.width / oriented.width, size.height / oriented.height)
        let transform = orientation
            .concatenating(CGAffineTransform(translationX: -oriented.minX, y: -oriented.minY))
            .concatenating(CGAffineTransform(scaleX: scale, y: scale))
            .concatenating(CGAffineTransform(translationX: (size.width - oriented.width * scale) / 2,
                                             y: (size.height - oriented.height * scale) / 2))
        let layer = AVMutableVideoCompositionLayerInstruction(assetTrack: video)
        layer.setTransform(transform, at: .zero)
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: span)
        instruction.layerInstructions = [layer]
        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = size
        videoComposition.frameDuration = frameDuration
        videoComposition.instructions = [instruction]

        let selectTrack = try await addSound(select, at: cues.tap, volume: 0.85, to: composition)
        let feedbackTrack = try await addSound(feedback, at: cues.feedback, volume: 0.45, to: composition)
        let mix = AVMutableAudioMix()
        mix.inputParameters = [selectTrack, feedbackTrack].map(\.parameters)
        let videoSettings = format == .appPreview ? bgra
            : [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]
        let videoOutput = AVAssetReaderVideoCompositionOutput(videoTracks: [video], videoSettings: videoSettings)
        videoOutput.videoComposition = videoComposition
        let audioOutput = AVAssetReaderAudioMixOutput(audioTracks: [selectTrack, feedbackTrack].map(\.track), audioSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 48_000, AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false,
        ])
        audioOutput.audioMix = mix
        let reader = try AVAssetReader(asset: composition)
        reader.timeRange = CMTimeRange(start: .zero, duration: span)
        reader.add(videoOutput)
        reader.add(audioOutput)

        let writer = try AVAssetWriter(outputURL: destination, fileType: .mp4)
        writer.shouldOptimizeForNetworkUse = true
        let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: format == .appPreview ? AVVideoCodecType.h264 : AVVideoCodecType.hevc,
            AVVideoWidthKey: Int(size.width), AVVideoHeightKey: Int(size.height),
            AVVideoCompressionPropertiesKey: format.compression,
        ])
        let audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: [
            AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 48_000,
            AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 256_000,
        ])
        writer.add(videoInput)
        writer.add(audioInput)
        let pixels = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: videoInput, sourcePixelBufferAttributes: nil)
        guard reader.startReading(), writer.startWriting() else {
            throw reader.error ?? writer.error ?? PreviewError("Could not start encoding the preview.")
        }
        writer.startSession(atSourceTime: .zero)
        try await drain(pixels, from: videoOutput, frameCount: span.value, audio: audioInput,
                        from: audioOutput, writer: writer, reader: reader,
                        island: format == .appPreview && orientation == .identity ? island : nil)
        writer.endSession(atSourceTime: span)
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? PreviewError("Could not save the preview.") }
        try await verify(destination, duration: span, size: size)
        print("\(destination.path) • \(String(format: "%.2f", span.seconds)) s • \(Int(size.width))×\(Int(size.height)) • 30 fps")
    }

    /// Magenta bookends identify the first and last content frames independently of launch delay.
    private static func slateRange(in asset: AVAsset, track: AVAssetTrack) throws -> (CMTimeRange, CGRect?) {
        let reader = try AVAssetReader(asset: asset)
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: bgra)
        output.alwaysCopiesSampleData = false
        reader.add(output)
        guard reader.startReading() else { throw reader.error ?? PreviewError("Could not scan the recording.") }
        var sawSlate = false
        var start: CMTime?
        var island: CGRect?
        while let sample = output.copyNextSampleBuffer() {
            guard let frame = sample.imageBuffer else { continue }
            let slate = isSlate(frame)
            let time = sample.presentationTimeStamp
            if let start, slate { return (CMTimeRange(start: start, end: time), island) }
            if slate { sawSlate = true }
            if sawSlate, start == nil, !slate {
                start = time
                island = systemIsland(in: frame)
            }
        }
        throw reader.error ?? PreviewError("The recording needs both the opening and closing magenta slates.")
    }

    private static func isSlate(_ frame: CVPixelBuffer) -> Bool {
        CVPixelBufferLockBaseAddress(frame, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(frame, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(frame) else { return false }
        let x = CVPixelBufferGetWidth(frame) / 10
        let y = CVPixelBufferGetHeight(frame) / 10
        let pixel = base.assumingMemoryBound(to: UInt8.self) + y * CVPixelBufferGetBytesPerRow(frame) + x * 4
        return pixel[2] > 170 && pixel[1] < 65 && pixel[0] > 70
    }

    /// Some simulators include the black Dynamic Island even when iOS overlays are hidden.
    private static func systemIsland(in frame: CVPixelBuffer) -> CGRect? {
        CVPixelBufferLockBaseAddress(frame, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(frame, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(frame) else { return nil }
        let width = CVPixelBufferGetWidth(frame)
        let height = CVPixelBufferGetHeight(frame)
        let stride = CVPixelBufferGetBytesPerRow(frame)
        let pixels = base.assumingMemoryBound(to: UInt8.self)
        func isDark(_ x: Int, _ y: Int) -> Bool { pixels[y * stride + x * 4 + 1] < 75 }
        var left = width / 2, right = left, top = height, bottom = 0
        for y in (height / 100)..<(height / 12) {
            guard isDark(width / 2, y), !isDark(width / 3, y), !isDark(width * 2 / 3, y) else { continue }
            var x1 = width / 2, x2 = x1
            while isDark(x1, y) { x1 -= 1 }
            while isDark(x2, y) { x2 += 1 }
            left = min(left, x1)
            right = max(right, x2)
            top = min(top, y)
            bottom = y
        }
        guard right - left > width / 8, bottom - top > height / 100 else { return nil }
        let box = CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
            .insetBy(dx: -6, dy: -6)
        return box.applying(CGAffineTransform(scaleX: 1 / CGFloat(width), y: 1 / CGFloat(height)))
    }

    /// Continue the captured background across the system overlay without changing the game viewport.
    private static func coverIsland(_ bounds: CGRect, in frame: CVPixelBuffer) {
        CVPixelBufferLockBaseAddress(frame, [])
        defer { CVPixelBufferUnlockBaseAddress(frame, []) }
        guard let base = CVPixelBufferGetBaseAddress(frame) else { return }
        let rect = bounds.applying(CGAffineTransform(scaleX: CGFloat(CVPixelBufferGetWidth(frame)),
                                                    y: CGFloat(CVPixelBufferGetHeight(frame)))).integral
        let stride = CVPixelBufferGetBytesPerRow(frame)
        let left = Int(rect.minX), right = Int(rect.maxX)
        for y in Int(rect.minY)..<Int(rect.maxY) {
            let row = base.assumingMemoryBound(to: UInt8.self) + y * stride
            for x in left..<right {
                for channel in 0..<3 {
                    let a = Int(row[(left - 1) * 4 + channel])
                    let b = Int(row[right * 4 + channel])
                    row[x * 4 + channel] = UInt8(a + (b - a) * (x - left + 1) / (right - left + 1))
                }
            }
        }
    }

    private static func addSound(_ url: URL, at cues: [Double], volume: Float, to composition: AVMutableComposition) async throws
        -> (track: AVMutableCompositionTrack, parameters: AVMutableAudioMixInputParameters) {
        let asset = AVURLAsset(url: url)
        guard let source = try await asset.loadTracks(withMediaType: .audio).first,
              let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw PreviewError("Could not load sound \(url.lastPathComponent).")
        }
        let range = try await source.load(.timeRange)
        for cue in cues {
            try track.insertTimeRange(range, of: source, at: CMTime(seconds: cue, preferredTimescale: 48_000))
        }
        let parameters = AVMutableAudioMixInputParameters(track: track)
        parameters.setVolume(volume, at: .zero)
        return (track, parameters)
    }

    /// Simulator recordings skip unchanged frames. Hold their last image at each 30 fps timestamp.
    private static func drain(_ pixels: AVAssetWriterInputPixelBufferAdaptor, from videoOutput: AVAssetReaderOutput,
                              frameCount: Int64, audio: AVAssetWriterInput, from audioOutput: AVAssetReaderOutput,
                              writer: AVAssetWriter, reader: AVAssetReader, island: CGRect?) async throws {
        let video = pixels.assetWriterInput
        var next = videoOutput.copyNextSampleBuffer()
        var image: CVPixelBuffer?
        var index: Int64 = 0
        var audioFinished = false
        while index < frameCount || !audioFinished {
            guard writer.status == .writing, reader.status != .failed else {
                throw writer.error ?? reader.error ?? PreviewError("Encoding stopped early.")
            }
            var progressed = false
            if index < frameCount, video.isReadyForMoreMediaData {
                let time = CMTime(value: index, timescale: frameDuration.timescale)
                while let sample = next, image == nil || sample.presentationTimeStamp <= time {
                    if let frame = sample.imageBuffer {
                        if let island { coverIsland(island, in: frame) }
                        image = frame
                    }
                    next = videoOutput.copyNextSampleBuffer()
                }
                guard let image, pixels.append(image, withPresentationTime: time) else {
                    throw writer.error ?? PreviewError("Could not write the video frame at \(time.seconds)s.")
                }
                index += 1
                if index == frameCount { video.markAsFinished() }
                progressed = true
            }
            if !audioFinished, audio.isReadyForMoreMediaData {
                if let sample = audioOutput.copyNextSampleBuffer() {
                    guard audio.append(sample) else { throw writer.error ?? PreviewError("Could not write an audio sample.") }
                } else {
                    audio.markAsFinished()
                    audioFinished = true
                }
                progressed = true
            }
            if !progressed { try await Task.sleep(for: .milliseconds(5)) }
        }
    }

    private static func verify(_ url: URL, duration: CMTime, size: CGSize) async throws {
        let asset = AVURLAsset(url: url)
        guard let video = try await asset.loadTracks(withMediaType: .video).first,
              let audio = try await asset.loadTracks(withMediaType: .audio).first,
              try await video.load(.naturalSize) == size,
              try await video.load(.nominalFrameRate) == 30,
              abs(try await asset.load(.duration).seconds - duration.seconds) <= 1.0 / 30,
              let format = try await audio.load(.formatDescriptions).first,
              let description = CMAudioFormatDescriptionGetStreamBasicDescription(format),
              description.pointee.mFormatID == kAudioFormatMPEG4AAC,
              description.pointee.mChannelsPerFrame == 2,
              description.pointee.mSampleRate == 48_000 else {
            throw PreviewError("The exported file failed its video or stereo AAC format check.")
        }
    }
}
