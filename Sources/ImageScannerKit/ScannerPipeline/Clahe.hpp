//
//  Clahe.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 15/03/2025.
//

#ifndef Clahe_hpp
#define Clahe_hpp

#include "ScannerStep.hpp"
#include "DetectionConfig.hpp"
#include <opencv2/opencv.hpp>
#include <opencv2/imgproc.hpp>

class Clahe: public ScannerStep {

private:
    ClaheConfig config;

public:
    Clahe() : config() {}
    Clahe(ClaheConfig config) : config(config) {}

    void handle(cv::Mat &mat) override {
        Mat labImage;
        cv::cvtColor(mat, labImage, cv::COLOR_BGR2Lab);

        // Split LAB channels
        std::vector<cv::Mat> labChannels;
        cv::split(labImage, labChannels);

        // Apply CLAHE only to the L channel (brightness)
        cv::Ptr<cv::CLAHE> clahe = cv::createCLAHE(config.clipLimit, cv::Size(config.tileGridWidth, config.tileGridHeight));
        clahe->apply(labChannels[0], labChannels[0]);

        // Merge LAB channels back
        cv::merge(labChannels, labImage);

        // Convert back to BGR
        cv::cvtColor(labImage, mat, cv::COLOR_Lab2BGR);

        if(next){
            next->handle(mat);
        }
    };
};

#endif /* Clahe_hpp */
