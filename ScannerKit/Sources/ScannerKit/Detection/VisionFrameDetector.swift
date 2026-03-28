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

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])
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
        // After .right orientation, the effective image is portrait: width=bufferHeight, height=bufferWidth
        let imageSize = CGSize(width: bufferHeight, height: bufferWidth)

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
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else {
            return UIImage()
        }
        return UIImage(cgImage: cgImage, scale: 1.0, orientation: .right)
    }
}
