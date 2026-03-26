import Foundation
import ImageScannerKit

/// Swift-native configuration for the document detection pipeline.
/// All defaults match the production (iOS) pipeline values.
public struct DetectionConfiguration: Sendable {

    // MARK: - Blur

    public var blurKernelWidth: Int32
    public var blurKernelHeight: Int32

    // MARK: - Threshold

    public var thresholdValue: Double
    public var thresholdMaxValue: Double
    public var thresholdType: Int32

    // MARK: - Erosion

    public var erosionKernelWidth: Int32
    public var erosionKernelHeight: Int32
    public var erosionMorphShape: Int32

    // MARK: - Canny

    public var cannyLow: Double
    public var cannyHigh: Double
    public var cannyApertureSize: Int32

    // MARK: - CLAHE

    public var claheClipLimit: Double
    public var claheTileGridWidth: Int32
    public var claheTileGridHeight: Int32

    // MARK: - Polygon Detection

    public var polygonMinAreaThreshold: Double
    public var polygonMaxDistance: Double
    public var polygonFilterDistance: Double
    public var polygonEpsilonFactor: Double

    // MARK: - Auto-Snap

    public var autoSnapFrameBufferSize: Int32
    public var autoSnapVarianceTolerance: Double

    // MARK: - Factory

    public static let `default` = DetectionConfiguration()

    public init(
        blurKernelWidth: Int32 = 9,
        blurKernelHeight: Int32 = 9,
        thresholdValue: Double = 140.0,
        thresholdMaxValue: Double = 255.0,
        thresholdType: Int32 = 1,
        erosionKernelWidth: Int32 = 21,
        erosionKernelHeight: Int32 = 21,
        erosionMorphShape: Int32 = 0,
        cannyLow: Double = 0.0,
        cannyHigh: Double = 50.0,
        cannyApertureSize: Int32 = 3,
        claheClipLimit: Double = 3.0,
        claheTileGridWidth: Int32 = 8,
        claheTileGridHeight: Int32 = 8,
        polygonMinAreaThreshold: Double = 0.2,
        polygonMaxDistance: Double = 0.0,
        polygonFilterDistance: Double = 50.0,
        polygonEpsilonFactor: Double = 0.02,
        autoSnapFrameBufferSize: Int32 = 9,
        autoSnapVarianceTolerance: Double = 0.1
    ) {
        self.blurKernelWidth = blurKernelWidth
        self.blurKernelHeight = blurKernelHeight
        self.thresholdValue = thresholdValue
        self.thresholdMaxValue = thresholdMaxValue
        self.thresholdType = thresholdType
        self.erosionKernelWidth = erosionKernelWidth
        self.erosionKernelHeight = erosionKernelHeight
        self.erosionMorphShape = erosionMorphShape
        self.cannyLow = cannyLow
        self.cannyHigh = cannyHigh
        self.cannyApertureSize = cannyApertureSize
        self.claheClipLimit = claheClipLimit
        self.claheTileGridWidth = claheTileGridWidth
        self.claheTileGridHeight = claheTileGridHeight
        self.polygonMinAreaThreshold = polygonMinAreaThreshold
        self.polygonMaxDistance = polygonMaxDistance
        self.polygonFilterDistance = polygonFilterDistance
        self.polygonEpsilonFactor = polygonEpsilonFactor
        self.autoSnapFrameBufferSize = autoSnapFrameBufferSize
        self.autoSnapVarianceTolerance = autoSnapVarianceTolerance
    }

    // MARK: - ObjC Bridge

    public func toObjC() -> ISKDetectionConfig {
        let config = ISKDetectionConfig.default()
        config.blurKernelWidth = blurKernelWidth
        config.blurKernelHeight = blurKernelHeight
        config.thresholdValue = thresholdValue
        config.thresholdMaxValue = thresholdMaxValue
        config.thresholdType = thresholdType
        config.erosionKernelWidth = erosionKernelWidth
        config.erosionKernelHeight = erosionKernelHeight
        config.erosionMorphShape = erosionMorphShape
        config.cannyLow = cannyLow
        config.cannyHigh = cannyHigh
        config.cannyApertureSize = cannyApertureSize
        config.claheClipLimit = claheClipLimit
        config.claheTileGridWidth = claheTileGridWidth
        config.claheTileGridHeight = claheTileGridHeight
        config.polygonMinAreaThreshold = polygonMinAreaThreshold
        config.polygonMaxDistance = polygonMaxDistance
        config.polygonFilterDistance = polygonFilterDistance
        config.polygonEpsilonFactor = polygonEpsilonFactor
        config.autoSnapFrameBufferSize = autoSnapFrameBufferSize
        config.autoSnapVarianceTolerance = autoSnapVarianceTolerance
        return config
    }
}
