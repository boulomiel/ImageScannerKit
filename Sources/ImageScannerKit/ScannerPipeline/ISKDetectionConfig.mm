//
//  ISKDetectionConfig.mm
//  ImageScannerKit
//
//  Created by Claude on 26/03/2026.
//

#import "ISKDetectionConfig.h"
#import "DetectionConfig.hpp"

@interface ISKDetectionConfig (Internal)
- (DetectionConfig)toCppConfig;
@end

@implementation ISKDetectionConfig

+ (instancetype)defaultConfig {
    ISKDetectionConfig *config = [[ISKDetectionConfig alloc] init];

    // Blur defaults
    config.blurKernelWidth = 9;
    config.blurKernelHeight = 9;

    // Threshold defaults
    config.thresholdValue = 140.0;
    config.thresholdMaxValue = 255.0;
    config.thresholdType = 1; // THRESH_BINARY_INV

    // Erosion defaults
    config.erosionKernelWidth = 21;
    config.erosionKernelHeight = 21;
    config.erosionMorphShape = 0; // MORPH_RECT

    // Canny defaults
    config.cannyLow = 0.0;
    config.cannyHigh = 50.0;
    config.cannyApertureSize = 3;

    // CLAHE defaults
    config.claheClipLimit = 3.0;
    config.claheTileGridWidth = 8;
    config.claheTileGridHeight = 8;

    // Polygon defaults
    config.polygonMinAreaThreshold = 0.2;
    config.polygonMaxDistance = 0.0;
    config.polygonFilterDistance = 50.0;
    config.polygonEpsilonFactor = 0.02;

    // Auto-snap defaults
    config.autoSnapFrameBufferSize = 9;
    config.autoSnapVarianceTolerance = 0.1;

    return config;
}

- (DetectionConfig)toCppConfig {
    DetectionConfig cppConfig;

    cppConfig.blur.kernelWidth = self.blurKernelWidth;
    cppConfig.blur.kernelHeight = self.blurKernelHeight;

    cppConfig.threshold.value = self.thresholdValue;
    cppConfig.threshold.maxValue = self.thresholdMaxValue;
    cppConfig.threshold.type = self.thresholdType;

    cppConfig.erosion.kernelWidth = self.erosionKernelWidth;
    cppConfig.erosion.kernelHeight = self.erosionKernelHeight;
    cppConfig.erosion.morphShape = static_cast<cv::MorphShapes>(self.erosionMorphShape);

    cppConfig.canny.low = self.cannyLow;
    cppConfig.canny.high = self.cannyHigh;
    cppConfig.canny.apertureSize = self.cannyApertureSize;

    cppConfig.clahe.clipLimit = self.claheClipLimit;
    cppConfig.clahe.tileGridWidth = self.claheTileGridWidth;
    cppConfig.clahe.tileGridHeight = self.claheTileGridHeight;

    cppConfig.polygon.minAreaThreshold = self.polygonMinAreaThreshold;
    cppConfig.polygon.maxDistance = self.polygonMaxDistance;
    cppConfig.polygon.filterDistance = self.polygonFilterDistance;
    cppConfig.polygon.epsilonFactor = self.polygonEpsilonFactor;

    cppConfig.autoSnap.frameBufferSize = self.autoSnapFrameBufferSize;
    cppConfig.autoSnap.varianceTolerance = self.autoSnapVarianceTolerance;

    return cppConfig;
}

@end
