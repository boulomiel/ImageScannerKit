import Foundation
import Combine
import CoreGraphics

public struct DetectionTelemetry: Sendable {
    public let pipelineType: DetectionPipelineType
    public let processingTimeMs: Double
    public let detected: Bool
    public let cornerCount: Int
    public let confidence: Double
    public let imageSize: CGSize
    public let timestamp: Date

    public init(result: DetectionResult, imageSize: CGSize) {
        self.pipelineType = result.pipelineType
        self.processingTimeMs = result.processingTime * 1000
        self.detected = result.isDetected
        self.cornerCount = result.corners.count
        self.confidence = result.confidence
        self.imageSize = imageSize
        self.timestamp = Date()
    }

    public func summary() -> String {
        let status = detected ? "DETECTED" : "NOT DETECTED"
        return "[\(pipelineType.rawValue)] \(status) | \(String(format: "%.1f", processingTimeMs))ms | confidence: \(String(format: "%.2f", confidence)) | corners: \(cornerCount) | image: \(Int(imageSize.width))x\(Int(imageSize.height))"
    }
}
