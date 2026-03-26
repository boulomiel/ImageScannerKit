import UIKit
import Combine

@MainActor
public final class PipelineRouter: @unchecked Sendable {

    public static let shared = PipelineRouter()

    private static let userDefaultsKey = "com.scanbee.detectionPipeline"

    public let telemetrySubject = PassthroughSubject<DetectionTelemetry, Never>()

    private lazy var openCVDetector: OpenCVDocumentDetector = .init()
    private lazy var visionDetector: VisionDocumentDetector = .init()

    public var activePipeline: DetectionPipelineType = .vision
//    {
//        get {
//            guard let raw = UserDefaults.standard.string(forKey: Self.userDefaultsKey),
//                  let type = DetectionPipelineType(rawValue: raw) else {
//                return .openCV
//            }
//            return type
//        }
//        set {
//            #if DEBUG || QA
//            UserDefaults.standard.set(newValue.rawValue, forKey: Self.userDefaultsKey)
//            #endif
//        }
//    }

    private init() {}

    public func detector() -> any DocumentDetecting {
        switch activePipeline {
        case .openCV:
            return openCVDetector
        case .vision:
            return visionDetector
        }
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
