import Foundation
import CoreGraphics

public enum DetectionPipelineType: String, Sendable {
    case openCV
    case vision
}

public struct DetectionResult: Sendable {
    public let corners: [CGPoint]
    public let confidence: Double
    public let processingTime: TimeInterval
    public let pipelineType: DetectionPipelineType

    public var isDetected: Bool { corners.count == 4 }

    public init(
        corners: [CGPoint],
        confidence: Double,
        processingTime: TimeInterval,
        pipelineType: DetectionPipelineType
    ) {
        self.corners = corners
        self.confidence = confidence
        self.processingTime = processingTime
        self.pipelineType = pipelineType
    }

    public static func empty(pipelineType: DetectionPipelineType, processingTime: TimeInterval = 0) -> DetectionResult {
        DetectionResult(corners: [], confidence: 0, processingTime: processingTime, pipelineType: pipelineType)
    }
}
