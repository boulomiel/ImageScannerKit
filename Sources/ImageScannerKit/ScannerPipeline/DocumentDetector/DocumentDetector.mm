//
//  DocumentDetector.m
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 17/03/2025.
//

#import <Foundation/Foundation.h>
#import "DocumentDetector.hpp"
#import "CameraHandler.h"
#import "DetectionConfig.hpp"
#import "Erosion.hpp"
#import "Thresholded.hpp"
#import "GrayScale.hpp"
#import "Blurry.hpp"
#import "Cannyied.hpp"
#import "ScannerStep.hpp"
#import "DetectPolygon.hpp"
#import "AutoSnapHandler.hpp"
#import "PointToCGConverter.hpp"
#import "Clahe.hpp"

#import <opencv2/opencv.hpp>
#import <opencv2/imgcodecs/ios.h>
#include <memory>

using namespace cv;

@implementation DocumentDetector

- (void)detectDocumentIn:(Mat &)image completion:(void (^)(Mat, std::vector<cv::Point>)) completion {
    DetectionConfig config = DetectionConfig::defaultConfig();

    Mat baseImage, image_copy;
    cvtColor(image, image, COLOR_BGR2BGRA);

    cvtColor(image, baseImage, COLOR_BGR2RGB);
    image.copyTo(image_copy);

    auto grayScale = std::make_unique<GrayScale>();
    auto blurry = std::make_unique<Blurry>(config.blur);
    auto thresHolded = std::make_unique<Thresholded>(config.threshold);
    auto openErosion = std::make_unique<Erosion>(MORPH_OPEN, config.erosion);
    auto closeErosion = std::make_unique<Erosion>(MORPH_CLOSE, config.erosion);
    auto canny = std::make_unique<Cannyied>(config.canny);
    auto detectPolygon = std::make_unique<DetectPolygon>(config.polygon, [&](const std::vector<cv::Point> points){
        completion(baseImage, points);
    });

    // Canonical pipeline order (matches iOS/production path)
    grayScale->setNext(blurry.get());
    blurry->setNext(closeErosion.get());
    closeErosion->setNext(thresHolded.get());
    thresHolded->setNext(openErosion.get());
    openErosion->setNext(canny.get());
    canny->setNext(detectPolygon.get());

    grayScale->handle(image_copy);
}

@end
