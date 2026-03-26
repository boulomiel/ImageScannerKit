import UIKit
import ImageScannerKit

public final class OpenCVDocumentDetector: DocumentDetecting, @unchecked Sendable {

    private let detector = DocumentDetectorIOS()

    public init() {}

    public var pipelineType: DetectionPipelineType { .openCV }

    public func detect(in image: UIImage) async -> DetectionResult {
        await detect(in: image, with: .default)
    }

    public func detect(in image: UIImage, with config: DetectionConfiguration) async -> DetectionResult {
        let start = CFAbsoluteTimeGetCurrent()
        let objcConfig = config.toObjC()

        let corners: [CGPoint] = await withCheckedContinuation { continuation in
            detector.detectDocument(in: image, with: objcConfig) { _, cornerPoints in
                let points = cornerPoints?.compactMap { $0.cgPointValue } ?? []
                continuation.resume(returning: points)
            }
        }

        let elapsed = CFAbsoluteTimeGetCurrent() - start
        return DetectionResult(
            corners: corners,
            confidence: corners.count == 4 ? 1.0 : 0.0,
            processingTime: elapsed,
            pipelineType: .openCV
        )
    }
}
