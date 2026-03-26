import Testing
@testable import ScannerKit
import ImageScannerKit

@Suite("DetectionConfiguration Tests")
struct DetectionConfigurationTests {

    @Test("Default config values match production defaults")
    func defaultConfigMatchesProduction() {
        let config = DetectionConfiguration.default

        #expect(config.blurKernelWidth == 9)
        #expect(config.blurKernelHeight == 9)
        #expect(config.thresholdValue == 140.0)
        #expect(config.thresholdMaxValue == 255.0)
        #expect(config.thresholdType == 1) // THRESH_BINARY_INV
        #expect(config.erosionKernelWidth == 21)
        #expect(config.erosionKernelHeight == 21)
        #expect(config.erosionMorphShape == 0) // MORPH_RECT
        #expect(config.cannyLow == 0.0)
        #expect(config.cannyHigh == 50.0)
        #expect(config.cannyApertureSize == 3)
        #expect(config.claheClipLimit == 3.0)
        #expect(config.claheTileGridWidth == 8)
        #expect(config.claheTileGridHeight == 8)
        #expect(config.polygonMinAreaThreshold == 0.2)
        #expect(config.polygonMaxDistance == 0.0)
        #expect(config.polygonFilterDistance == 50.0)
        #expect(config.polygonEpsilonFactor == 0.02)
        #expect(config.autoSnapFrameBufferSize == 9)
        #expect(config.autoSnapVarianceTolerance == 0.1)
    }

    @Test("ObjC bridge round-trip preserves values")
    func objcBridgeRoundTrip() {
        let config = DetectionConfiguration.default
        let objcConfig = config.toObjC()

        #expect(objcConfig.blurKernelWidth == config.blurKernelWidth)
        #expect(objcConfig.blurKernelHeight == config.blurKernelHeight)
        #expect(objcConfig.thresholdValue == config.thresholdValue)
        #expect(objcConfig.thresholdMaxValue == config.thresholdMaxValue)
        #expect(objcConfig.thresholdType == config.thresholdType)
        #expect(objcConfig.erosionKernelWidth == config.erosionKernelWidth)
        #expect(objcConfig.erosionKernelHeight == config.erosionKernelHeight)
        #expect(objcConfig.erosionMorphShape == config.erosionMorphShape)
        #expect(objcConfig.cannyLow == config.cannyLow)
        #expect(objcConfig.cannyHigh == config.cannyHigh)
        #expect(objcConfig.cannyApertureSize == config.cannyApertureSize)
        #expect(objcConfig.claheClipLimit == config.claheClipLimit)
        #expect(objcConfig.claheTileGridWidth == config.claheTileGridWidth)
        #expect(objcConfig.claheTileGridHeight == config.claheTileGridHeight)
        #expect(objcConfig.polygonMinAreaThreshold == config.polygonMinAreaThreshold)
        #expect(objcConfig.polygonMaxDistance == config.polygonMaxDistance)
        #expect(objcConfig.polygonFilterDistance == config.polygonFilterDistance)
        #expect(objcConfig.polygonEpsilonFactor == config.polygonEpsilonFactor)
        #expect(objcConfig.autoSnapFrameBufferSize == config.autoSnapFrameBufferSize)
        #expect(objcConfig.autoSnapVarianceTolerance == config.autoSnapVarianceTolerance)
    }

    @Test("Custom config override works")
    func customConfigOverride() {
        let config = DetectionConfiguration(
            blurKernelWidth: 15,
            blurKernelHeight: 15,
            thresholdValue: 100.0,
            cannyHigh: 80.0,
            polygonMinAreaThreshold: 0.3
        )

        #expect(config.blurKernelWidth == 15)
        #expect(config.blurKernelHeight == 15)
        #expect(config.thresholdValue == 100.0)
        #expect(config.cannyHigh == 80.0)
        #expect(config.polygonMinAreaThreshold == 0.3)

        // Other values remain at defaults
        #expect(config.erosionKernelWidth == 21)
        #expect(config.cannyLow == 0.0)
    }

    @Test("ISKDetectionConfig.defaultConfig matches Swift defaults")
    func iskDefaultConfigMatchesSwift() {
        let objcConfig = ISKDetectionConfig.default()
        let swiftConfig = DetectionConfiguration.default

        #expect(objcConfig.blurKernelWidth == swiftConfig.blurKernelWidth)
        #expect(objcConfig.thresholdValue == swiftConfig.thresholdValue)
        #expect(objcConfig.cannyHigh == swiftConfig.cannyHigh)
        #expect(objcConfig.polygonMinAreaThreshold == swiftConfig.polygonMinAreaThreshold)
        #expect(objcConfig.autoSnapFrameBufferSize == swiftConfig.autoSnapFrameBufferSize)
    }
}
