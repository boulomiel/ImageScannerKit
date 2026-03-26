//
//  Blurry.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 10/03/2025.
//

#ifndef Blurry_hpp
#define Blurry_hpp

#include "ScannerStep.hpp"
#include "DetectionConfig.hpp"
#include <opencv2/opencv.hpp>

using namespace cv;

class Blurry: public ScannerStep {

private:
    BlurConfig config;

public:
    Blurry() : config() {}
    Blurry(BlurConfig config) : config(config) {}

    void handle(cv::Mat &mat) override {
        blur(mat, mat, cv::Size(config.kernelWidth, config.kernelHeight));
        if (next) {
            next->handle(mat);
        }
    };
};

#endif /* Blurry_hpp */
