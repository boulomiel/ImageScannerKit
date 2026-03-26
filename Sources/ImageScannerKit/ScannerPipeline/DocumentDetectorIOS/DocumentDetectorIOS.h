//
//  DocumentDetectorIOS.h
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 17/03/2025.
//

#ifndef DocumentDetectorIOS_h
#define DocumentDetectorIOS_h

#import <UIKit/UIKit.h>

@class ISKDetectionConfig;

NS_SWIFT_UI_ACTOR
@interface DocumentDetectorIOS : NSObject

- (void)detectDocumentIn:(UIImage *)image
              completion:(void (^)(UIImage *processedImage, NSArray<NSValue *> *cornerPoints))completion;

- (void)detectDocumentIn:(UIImage *)image
              withConfig:(ISKDetectionConfig *)config
              completion:(void (^)(UIImage *processedImage, NSArray<NSValue *> *cornerPoints))completion;

@end


#endif /* DocumentDetectorIOS_h */
