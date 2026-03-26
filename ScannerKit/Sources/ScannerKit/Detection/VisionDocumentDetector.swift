import UIKit
import Vision

public final class VisionDocumentDetector: DocumentDetecting, @unchecked Sendable {

    public init() {}

    public var pipelineType: DetectionPipelineType { .vision }

    public func detect(in image: UIImage) async -> DetectionResult {
        await detect(in: image, with: .default)
    }

    public func detect(in image: UIImage, with config: DetectionConfiguration) async -> DetectionResult {
        guard let cgImage = image.cgImage else {
            return .empty(pipelineType: .vision)
        }

        let imageSize = CGSize(width: cgImage.width, height: cgImage.height)
        let start = CFAbsoluteTimeGetCurrent()

        let result: DetectionResult = await withCheckedContinuation { continuation in
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            let request = VNDetectDocumentSegmentationRequest()

            do {
                try handler.perform([request])
            } catch {
                let elapsed = CFAbsoluteTimeGetCurrent() - start
                continuation.resume(returning: .empty(pipelineType: .vision, processingTime: elapsed))
                return
            }

            let elapsed = CFAbsoluteTimeGetCurrent() - start

            guard let observation = request.results?.first as? VNRectangleObservation else {
                continuation.resume(returning: .empty(pipelineType: .vision, processingTime: elapsed))
                return
            }

            // Vision returns normalized coordinates (0-1, origin bottom-left).
            // Convert to pixel coordinates with UIKit origin (top-left).
            let corners = Self.convertCorners(from: observation, imageSize: imageSize)

            continuation.resume(returning: DetectionResult(
                corners: corners,
                confidence: Double(observation.confidence),
                processingTime: elapsed,
                pipelineType: .vision
            ))
        }

        return result
    }

    /// Converts Vision's normalized bottom-left-origin coordinates to
    /// pixel-scale top-left-origin coordinates matching OpenCV's corner order (TL, TR, BR, BL).
    private static func convertCorners(from observation: VNRectangleObservation, imageSize: CGSize) -> [CGPoint] {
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
}
