//
//  DocumentDetectorIOS.m
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 17/03/2025.
//

#import <Foundation/Foundation.h>
#import "DocumentDetectorIOS.h"
#import "ISKDetectionConfig.h"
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
#import <memory>

using namespace cv;
using namespace std;

@interface ISKDetectionConfig (Internal)
- (DetectionConfig)toCppConfig;
@end

@implementation DocumentDetectorIOS

PointToCGConverter *converter = [[PointToCGConverter alloc] init];
Mat mat, image_copy;

- (void)detectDocumentIn:(UIImage *)image completion:(void (^)(UIImage *, NSArray<NSValue *> *))completion {
    [self detectDocumentIn:image withConfig:[ISKDetectionConfig defaultConfig] completion:completion];
}

- (void)detectDocumentIn:(UIImage *)image withConfig:(ISKDetectionConfig *)iskConfig completion:(void (^)(UIImage *, NSArray<NSValue *> *))completion {
    DetectionConfig config = [iskConfig toCppConfig];

    UIImageToMat(image, mat);

    cvtColor(mat, mat, COLOR_BGR2BGRA);
    mat.copyTo(image_copy);

    auto grayScale = std::make_unique<GrayScale>();
    auto blurry = std::make_unique<Blurry>(config.blur);
    auto thresHolded = std::make_unique<Thresholded>(config.threshold);
    auto openErosion = std::make_unique<Erosion>(MORPH_OPEN, config.erosion);
    auto closeErosion = std::make_unique<Erosion>(MORPH_CLOSE, config.erosion);
    auto canny = std::make_unique<Cannyied>(config.canny);
    __weak typeof(self) weakSelf = self;

    auto detectPolygon = std::make_unique<DetectPolygon>(config.polygon, [&, weakSelf](const std::vector<cv::Point> points){
        if(!weakSelf) { return; }
        completion(MatToUIImage(mat), [converter convertPoint:points]);
    });

    // Canonical pipeline order
    grayScale->setNext(blurry.get());
    blurry->setNext(closeErosion.get());
    closeErosion->setNext(thresHolded.get());
    thresHolded->setNext(openErosion.get());
    openErosion->setNext(canny.get());
    canny->setNext(detectPolygon.get());
    grayScale->handle(image_copy);
}

@end
