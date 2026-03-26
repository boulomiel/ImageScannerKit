//
//  Cannyied.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 03/03/2025.
//

#ifndef Cannyied_hpp
#define Cannyied_hpp

#include "ScannerStep.hpp"
#include "DetectionConfig.hpp"
#include <opencv2/opencv.hpp>

using namespace cv;

class Cannyied: public ScannerStep {

private:
    CannyConfig config;

public:
    Cannyied() : config() {}
    Cannyied(CannyConfig config) : config(config) {}

    void handle(cv::Mat &mat) override {
        Canny(mat, mat, config.low, config.high, config.apertureSize);
        if (next) {
            next->handle(mat);
        }
    };
};

#endif /* Cannyied_hpp */
