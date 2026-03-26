//
//  FrameValidator.hpp
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 11/03/2025.
//

#ifndef FrameValidator_hpp
#define FrameValidator_hpp

#include <opencv2/opencv.hpp>

struct FrameValidator {

private:
    std::vector<std::vector<cv::Point>> sortedPoints;
    double varianceTolerance;

public:
    FrameValidator(std::vector<std::vector<cv::Point>> sortedPoints, double varianceTolerance = 0.1)
        : sortedPoints(sortedPoints), varianceTolerance(varianceTolerance) {}

    bool validate() {
        for (int i = 0; i < sortedPoints.size(); i++) {
            auto points = sortedPoints[i];

            if (points.size() < 4) { return false; };

            double xSum = 0;
            double ySum = 0;

            for (int j = 0; j < points.size(); j++) {
                auto point = points[j];
                xSum += point.x;
                ySum += point.y;
            }

            double currentAverageX = xSum / points.size();
            double currentAverageY = ySum / points.size();
            double minX = points[0].x;
            double minY = points[0].y;
            double maxX = minX * (1.0 + varianceTolerance);
            double maxY = minY * (1.0 + varianceTolerance);

            if (currentAverageX > maxX || currentAverageY > maxY) {
                return false;
            } else {
                return true;
            }
        };
        return true;
    };
};

#endif /* FrameValidator_hpp */
