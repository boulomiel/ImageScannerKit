import UIKit
import Combine
import ImageScannerKit

@MainActor
public final class PipelineRouter: @unchecked Sendable {

    public static let shared = PipelineRouter()

    public let telemetrySubject = PassthroughSubject<DetectionTelemetry, Never>()

    private lazy var openCVDetector: OpenCVDocumentDetector = .init()
    private lazy var visionDetector: VisionDocumentDetector = .init()
    
    // decides if using opencv detection or Vision x OpenCV
    public var activePipeline: DetectionPipelineType = .vision
    private var cameraHandler: CameraViewAction?
    
    private init() {}

    public func detector() -> any DocumentDetecting {
        switch activePipeline {
        case .openCV:
            return openCVDetector
        case .vision:
            return visionDetector
        }
    }
    
    public func cameraHandler(cameraEvent: CurrentValueSubject<Flow, Never>) -> CameraViewAction {
        if let cameraHandler {
            return cameraHandler
        }
        switch activePipeline {
        case .openCV:
            cameraHandler = SharedCamera.shared.cameraViewHandler
        case .vision:
            cameraHandler = VisionCameraViewHandler(cameraEvent: cameraEvent)
        }
        return cameraHandler!
    }

    public func detect(in image: UIImage, with config: DetectionConfiguration = .default) async -> DetectionResult {
        let activeDetector = detector()
        let result = await activeDetector.detect(in: image, with: config)

        let imageSize: CGSize
        if let cg = image.cgImage {
            imageSize = CGSize(width: cg.width, height: cg.height)
        } else {
            imageSize = image.size
        }

        let telemetry = DetectionTelemetry(result: result, imageSize: imageSize)
        telemetrySubject.send(telemetry)

        return result
    }
}
