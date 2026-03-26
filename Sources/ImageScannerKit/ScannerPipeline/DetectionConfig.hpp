//
//  DetectionConfig.hpp
//  ImageScannerKit
//
//  Created by Claude on 26/03/2026.
//

#ifndef DetectionConfig_hpp
#define DetectionConfig_hpp

#include <opencv2/opencv.hpp>

struct BlurConfig {
    int kernelWidth = 9;
    int kernelHeight = 9;
};

struct ThresholdConfig {
    double value = 140.0;
    double maxValue = 255.0;
    int type = cv::THRESH_BINARY_INV;
};

struct ErosionConfig {
    int kernelWidth = 21;
    int kernelHeight = 21;
    cv::MorphShapes morphShape = cv::MORPH_RECT;
};

struct CannyConfig {
    double low = 0.0;
    double high = 50.0;
    int apertureSize = 3;
};

struct ClaheConfig {
    double clipLimit = 3.0;
    int tileGridWidth = 8;
    int tileGridHeight = 8;
};

struct PolygonConfig {
    double minAreaThreshold = 0.2;
    double maxDistance = 0.0;
    double filterDistance = 50.0;
    double epsilonFactor = 0.02;
};

struct AutoSnapConfig {
    int frameBufferSize = 9;
    double varianceTolerance = 0.1;
};

struct DetectionConfig {
    BlurConfig blur;
    ThresholdConfig threshold;
    ErosionConfig erosion;
    CannyConfig canny;
    ClaheConfig clahe;
    PolygonConfig polygon;
    AutoSnapConfig autoSnap;

    static DetectionConfig defaultConfig() {
        return DetectionConfig();
    }
};

#endif /* DetectionConfig_hpp */
