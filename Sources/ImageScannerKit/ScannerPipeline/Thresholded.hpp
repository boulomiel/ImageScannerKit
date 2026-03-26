//
//  Thresholded.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 03/03/2025.
//

#ifndef Thresholded_hpp
#define Thresholded_hpp

#include "ScannerStep.hpp"
#include "DetectionConfig.hpp"
#include <opencv2/opencv.hpp>

class Thresholded: public ScannerStep {

private:
    ThresholdConfig config;

public:
    Thresholded() : config() {}
    Thresholded(ThresholdConfig config) : config(config) {}

    void handle(cv::Mat &mat) override {
        threshold(mat, mat, config.value, config.maxValue, config.type);
        if (next) {
            next->handle(mat);
        }
    }
};

#endif /* Thresholded_hpp */
