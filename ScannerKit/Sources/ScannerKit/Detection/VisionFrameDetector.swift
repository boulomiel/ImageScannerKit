import CoreImage
import UIKit
import Vision

public struct FrameDetectionResult: Sendable {
    public let corners: [CGPoint]
    public let confidence: Float
    public let frameImage: UIImage

    public init(corners: [CGPoint], confidence: Float, frameImage: UIImage) {
        self.corners = corners
        self.confidence = confidence
        self.frameImage = frameImage
    }
}

@Observable
@MainActor
public final class VisionFrameDetector {

    private let ciContext = CIContext()
    private nonisolated(unsafe) var isProcessing = false

    public init() {}

    public nonisolated func detect(in pixelBuffer: CVPixelBuffer) -> FrameDetectionResult? {
        guard !isProcessing else { return nil }
        isProcessing = true
        defer { isProcessing = false }

        // videoRotationAngle=90 on the capture connection delivers portrait-oriented buffers,
        // so we use .up (no additional rotation needed).
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        let request = VNDetectDocumentSegmentationRequest()

        do {
            try handler.perform([request])
        } catch {
            return nil
        }

        guard let observation = request.results?.first as? VNRectangleObservation else {
            return nil
        }

        let bufferWidth = CVPixelBufferGetWidth(pixelBuffer)
        let bufferHeight = CVPixelBufferGetHeight(pixelBuffer)
        // Buffer is already portrait (1080×1920) thanks to videoRotationAngle=90
        let imageSize = CGSize(width: bufferWidth, height: bufferHeight)

        let corners = Self.convertCorners(from: observation, imageSize: imageSize)
        let frameImage = pixelBufferToUIImage(pixelBuffer)

        return FrameDetectionResult(
            corners: corners,
            confidence: observation.confidence,
            frameImage: frameImage
        )
    }

    // MARK: - Corner Conversion

    /// Converts Vision's normalized bottom-left-origin coordinates to
    /// pixel-scale top-left-origin coordinates matching OpenCV's corner order (TL, TR, BR, BL).
    nonisolated static func convertCorners(from observation: VNRectangleObservation, imageSize: CGSize) -> [CGPoint] {
        func convert(_ point: CGPoint) -> CGPoint {
            CGPoint(
                x: point.x * imageSize.width,
                y: (1.0 - point.y) * imageSize.height
            )
        }

        return [
            convert(observation.topLeft),
            convert(observation.topRight),
            convert(observation.bottomRight),
            convert(observation.bottomLeft)
        ]
    }

    // MARK: - Pixel Buffer → UIImage

    private nonisolated func pixelBufferToUIImage(_ pixelBuffer: CVPixelBuffer) -> UIImage {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        // Buffer is already portrait (videoRotationAngle=90), no orientation adjustment needed.
        // The CGImage pixel data matches the portrait corner coordinate space directly.
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else {
            return UIImage()
        }
        return UIImage(cgImage: cgImage)
    }
}
