import AVFoundation
import UIKit
import CoreImage

class VideoGenerator {
    enum VideoError: LocalizedError {
        case setupFailed
        case writingFailed(String)
        case imageMissing

        var errorDescription: String? {
            switch self {
            case .setupFailed: return "Failed to set up video writer."
            case .writingFailed(let msg): return "Video writing failed: \(msg)"
            case .imageMissing: return "Before or after image is missing."
            }
        }
    }

    static let shared = VideoGenerator()

    private let fps: Int32 = 30
    private let videoSize = CGSize(width: 1080, height: 1920)
    private let totalDuration: Double = 5.0
    private let beforeDuration: Double = 2.0
    private let crossfadeDuration: Double = 1.0
    private let afterDuration: Double = 2.0

    func generateVideo(before: UIImage, after: UIImage) async throws -> URL {
        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("cozify_\(UUID().uuidString).mp4")

        try? FileManager.default.removeItem(at: outputURL)

        guard let writer = try? AVAssetWriter(outputURL: outputURL, fileType: .mp4) else {
            throw VideoError.setupFailed
        }

        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(videoSize.width),
            AVVideoHeightKey: Int(videoSize.height)
        ]

        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
                kCVPixelBufferWidthKey as String: Int(videoSize.width),
                kCVPixelBufferHeightKey as String: Int(videoSize.height)
            ]
        )

        input.expectsMediaDataInRealTime = false
        writer.add(input)

        guard writer.startWriting() else {
            throw VideoError.writingFailed(writer.error?.localizedDescription ?? "Unknown")
        }
        writer.startSession(atSourceTime: .zero)

        let totalFrames = Int(totalDuration * Double(fps))
        let beforeFrames = Int(beforeDuration * Double(fps))
        let crossfadeFrames = Int(crossfadeDuration * Double(fps))

        let beforeCG = resizedImage(before)
        let afterCG = resizedImage(after)

        guard let beforeCG, let afterCG else {
            throw VideoError.imageMissing
        }

        for frameIndex in 0..<totalFrames {
            while !input.isReadyForMoreMediaData {
                try await Task.sleep(nanoseconds: 10_000_000)
            }

            let time = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
            let progress = Double(frameIndex) / Double(totalFrames)

            let panOffset = CGFloat(progress) * 40.0

            let alpha: CGFloat
            if frameIndex < beforeFrames {
                alpha = 0
            } else if frameIndex < beforeFrames + crossfadeFrames {
                alpha = CGFloat(frameIndex - beforeFrames) / CGFloat(crossfadeFrames)
            } else {
                alpha = 1.0
            }

            guard let pixelBuffer = createFrame(
                before: beforeCG,
                after: afterCG,
                alpha: alpha,
                panOffset: panOffset
            ) else { continue }

            adaptor.append(pixelBuffer, withPresentationTime: time)
        }

        input.markAsFinished()

        await withCheckedContinuation { continuation in
            writer.finishWriting {
                continuation.resume()
            }
        }

        if writer.status == .failed {
            throw VideoError.writingFailed(writer.error?.localizedDescription ?? "Unknown")
        }

        return outputURL
    }

    // MARK: - Frame Generation

    private func createFrame(before: CGImage, after: CGImage, alpha: CGFloat, panOffset: CGFloat) -> CVPixelBuffer? {
        var pixelBuffer: CVPixelBuffer?
        let attrs: [String: Any] = [
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ]

        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            Int(videoSize.width),
            Int(videoSize.height),
            kCVPixelFormatType_32ARGB,
            attrs as CFDictionary,
            &pixelBuffer
        )

        guard status == kCVReturnSuccess, let buffer = pixelBuffer else { return nil }

        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

        guard let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer),
            width: Int(videoSize.width),
            height: Int(videoSize.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
        ) else { return nil }

        let drawRect = CGRect(
            x: -panOffset,
            y: 0,
            width: videoSize.width + 40,
            height: videoSize.height
        )

        context.setAlpha(1.0)
        context.draw(before, in: drawRect)

        if alpha > 0 {
            context.setAlpha(alpha)
            context.draw(after, in: drawRect)
        }

        drawWatermark(in: context)

        return buffer
    }

    private func drawWatermark(in context: CGContext) {
        let text = "Cozify" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Georgia-Bold", size: 28) ?? UIFont.boldSystemFont(ofSize: 28),
            .foregroundColor: UIColor.white.withAlphaComponent(0.4)
        ]
        let textSize = text.size(withAttributes: attrs)

        UIGraphicsPushContext(context)
        context.saveGState()

        context.translateBy(x: 0, y: videoSize.height)
        context.scaleBy(x: 1, y: -1)

        let x = videoSize.width - textSize.width - 24
        let y = videoSize.height - textSize.height - 20
        text.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)

        context.restoreGState()
        UIGraphicsPopContext()
    }

    // MARK: - Helpers

    private func resizedImage(_ image: UIImage) -> CGImage? {
        let renderer = UIGraphicsImageRenderer(size: videoSize)
        let resized = renderer.image { ctx in
            image.draw(in: CGRect(origin: .zero, size: videoSize))
        }
        return resized.cgImage
    }
}
