//
//  Erosion.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 03/03/2025.
//

#ifndef Erosion_hpp
#define Erosion_hpp

#include "ScannerStep.hpp"
#include "DetectionConfig.hpp"
#include <opencv2/opencv.hpp>

using namespace cv;

class Erosion: public ScannerStep {

private:
    MorphTypes morphType;
    ErosionConfig config;

public:
    Erosion(MorphTypes morphType) : morphType(morphType), config() {}
    Erosion(MorphTypes morphType, ErosionConfig config) : morphType(morphType), config(config) {}

    void handle(cv::Mat &mat) override {
        Mat element = getStructuringElement(config.morphShape, cv::Size(config.kernelWidth, config.kernelHeight));
        morphologyEx(mat, mat, morphType, element);
        if (next) {
            next->handle(mat);
        }
    };
};

#endif /* Erosion_hpp */
