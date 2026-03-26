import UIKit

@MainActor
public protocol DocumentDetecting: Sendable {
    func detect(in image: UIImage) async -> DetectionResult
    func detect(in image: UIImage, with config: DetectionConfiguration) async -> DetectionResult
    var pipelineType: DetectionPipelineType { get }
}
