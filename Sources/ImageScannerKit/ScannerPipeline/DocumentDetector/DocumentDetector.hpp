//
//  DocumentDetector.h
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 17/03/2025.
//

#ifndef DocumentDetector_h
#define DocumentDetector_h

#include <UIKit/UIKit.h>
#include <opencv2/opencv.hpp>

@interface DocumentDetector : NSObject

- (void)detectDocumentIn:(cv::Mat &)image
              completion:(void (^)(cv::Mat processedImage, std::vector<cv::Point> cornerPoints))completion;

@end


#endif /* DocumentDetector_h */
