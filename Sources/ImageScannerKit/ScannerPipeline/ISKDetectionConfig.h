//
//  ISKDetectionConfig.h
//  ImageScannerKit
//
//  Created by Claude on 26/03/2026.
//

#ifndef ISKDetectionConfig_h
#define ISKDetectionConfig_h

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ISKDetectionConfig : NSObject

// Blur
@property (nonatomic, assign) int blurKernelWidth;
@property (nonatomic, assign) int blurKernelHeight;

// Threshold
@property (nonatomic, assign) double thresholdValue;
@property (nonatomic, assign) double thresholdMaxValue;
@property (nonatomic, assign) int thresholdType;

// Erosion
@property (nonatomic, assign) int erosionKernelWidth;
@property (nonatomic, assign) int erosionKernelHeight;
@property (nonatomic, assign) int erosionMorphShape;

// Canny
@property (nonatomic, assign) double cannyLow;
@property (nonatomic, assign) double cannyHigh;
@property (nonatomic, assign) int cannyApertureSize;

// CLAHE
@property (nonatomic, assign) double claheClipLimit;
@property (nonatomic, assign) int claheTileGridWidth;
@property (nonatomic, assign) int claheTileGridHeight;

// Polygon detection
@property (nonatomic, assign) double polygonMinAreaThreshold;
@property (nonatomic, assign) double polygonMaxDistance;
@property (nonatomic, assign) double polygonFilterDistance;
@property (nonatomic, assign) double polygonEpsilonFactor;

// Auto-snap
@property (nonatomic, assign) int autoSnapFrameBufferSize;
@property (nonatomic, assign) double autoSnapVarianceTolerance;

+ (instancetype)defaultConfig;

@end

NS_ASSUME_NONNULL_END

#endif /* ISKDetectionConfig_h */
