import Foundation
import UIKit

enum DetectionResultValidator {

    /// Validates that the detected corners form a reasonable quadrilateral.
    /// Returns true if all 4 corners are present and within the image bounds.
    static func isValidQuadrilateral(
        corners: [NSValue],
        imageSize: CGSize
    ) -> Bool {
        guard corners.count == 4 else { return false }

        let points = corners.map { $0.cgPointValue }

        // All points must be within image bounds
        for point in points {
            guard point.x >= 0, point.y >= 0,
                  point.x <= imageSize.width,
                  point.y <= imageSize.height else {
                return false
            }
        }

        // Area must be positive (non-degenerate)
        let area = shoelaceArea(points)
        return area > 0
    }

    /// Calculates the area fraction of the detected quadrilateral relative to the image.
    static func areaFraction(
        corners: [NSValue],
        imageSize: CGSize
    ) -> Double {
        guard corners.count == 4 else { return 0 }
        let points = corners.map { $0.cgPointValue }
        let quadArea = shoelaceArea(points)
        let imageArea = Double(imageSize.width * imageSize.height)
        guard imageArea > 0 else { return 0 }
        return quadArea / imageArea
    }

    /// Shoelace formula for polygon area.
    private static func shoelaceArea(_ points: [CGPoint]) -> Double {
        guard points.count >= 3 else { return 0 }
        var area: Double = 0
        let n = points.count
        for i in 0..<n {
            let j = (i + 1) % n
            area += Double(points[i].x) * Double(points[j].y)
            area -= Double(points[j].x) * Double(points[i].y)
        }
        return abs(area) / 2.0
    }
}
