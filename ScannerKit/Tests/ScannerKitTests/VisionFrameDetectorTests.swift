import XCTest
import Vision
@testable import ScannerKit

@MainActor
final class VisionFrameDetectorTests: XCTestCase {

    // MARK: - Corner Conversion

    func testConvertCornersNormalizedToPixel() {
        // Create a mock observation with known normalized coordinates
        let imageSize = CGSize(width: 1080, height: 1920)

        // Simulate Vision observation corners (normalized, bottom-left origin):
        // topLeft=(0.1, 0.9), topRight=(0.9, 0.9), bottomRight=(0.9, 0.1), bottomLeft=(0.1, 0.1)
        // After conversion (pixel, top-left origin):
        // TL = (0.1*1080, (1-0.9)*1920) = (108, 192)
        // TR = (0.9*1080, (1-0.9)*1920) = (972, 192)
        // BR = (0.9*1080, (1-0.1)*1920) = (972, 1728)
        // BL = (0.1*1080, (1-0.1)*1920) = (108, 1728)
        let observation = createMockObservation(
            topLeft: CGPoint(x: 0.1, y: 0.9),
            topRight: CGPoint(x: 0.9, y: 0.9),
            bottomRight: CGPoint(x: 0.9, y: 0.1),
            bottomLeft: CGPoint(x: 0.1, y: 0.1)
        )

        guard let obs = observation else {
            // VNRectangleObservation can't be easily mocked; skip if unavailable
            return
        }

        let corners = VisionFrameDetector.convertCorners(from: obs, imageSize: imageSize)

        XCTAssertEqual(corners.count, 4, "Should return 4 corners")

        // TL
        XCTAssertEqual(corners[0].x, 108, accuracy: 1.0, "TL.x should be ~108")
        XCTAssertEqual(corners[0].y, 192, accuracy: 1.0, "TL.y should be ~192")

        // TR
        XCTAssertEqual(corners[1].x, 972, accuracy: 1.0, "TR.x should be ~972")
        XCTAssertEqual(corners[1].y, 192, accuracy: 1.0, "TR.y should be ~192")

        // BR
        XCTAssertEqual(corners[2].x, 972, accuracy: 1.0, "BR.x should be ~972")
        XCTAssertEqual(corners[2].y, 1728, accuracy: 1.0, "BR.y should be ~1728")

        // BL
        XCTAssertEqual(corners[3].x, 108, accuracy: 1.0, "BL.x should be ~108")
        XCTAssertEqual(corners[3].y, 1728, accuracy: 1.0, "BL.y should be ~1728")
    }

    func testCornerOrderIsTLTRBRBL() {
        let imageSize = CGSize(width: 1000, height: 2000)
        let observation = createMockObservation(
            topLeft: CGPoint(x: 0.0, y: 1.0),
            topRight: CGPoint(x: 1.0, y: 1.0),
            bottomRight: CGPoint(x: 1.0, y: 0.0),
            bottomLeft: CGPoint(x: 0.0, y: 0.0)
        )

        guard let obs = observation else { return }

        let corners = VisionFrameDetector.convertCorners(from: obs, imageSize: imageSize)

        // TL should be top-left in UIKit coords (smallest x, smallest y)
        XCTAssertEqual(corners[0].x, 0, accuracy: 1.0, "TL.x")
        XCTAssertEqual(corners[0].y, 0, accuracy: 1.0, "TL.y")

        // TR should be top-right
        XCTAssertEqual(corners[1].x, 1000, accuracy: 1.0, "TR.x")
        XCTAssertEqual(corners[1].y, 0, accuracy: 1.0, "TR.y")

        // BR should be bottom-right
        XCTAssertEqual(corners[2].x, 1000, accuracy: 1.0, "BR.x")
        XCTAssertEqual(corners[2].y, 2000, accuracy: 1.0, "BR.y")

        // BL should be bottom-left
        XCTAssertEqual(corners[3].x, 0, accuracy: 1.0, "BL.x")
        XCTAssertEqual(corners[3].y, 2000, accuracy: 1.0, "BL.y")
    }

    // MARK: - FrameDetectionResult

    func testFrameDetectionResultInitialization() {
        let corners = [
            CGPoint(x: 100, y: 200),
            CGPoint(x: 900, y: 200),
            CGPoint(x: 900, y: 1800),
            CGPoint(x: 100, y: 1800)
        ]
        let image = UIImage()

        let result = FrameDetectionResult(corners: corners, confidence: 0.95, frameImage: image)

        XCTAssertEqual(result.corners.count, 4)
        XCTAssertEqual(result.confidence, 0.95, accuracy: 0.001)
        XCTAssertEqual(result.corners[0], CGPoint(x: 100, y: 200))
    }

    // MARK: - Frame Skipping

    func testDetectorInitializes() {
        let detector = VisionFrameDetector()
        XCTAssertNotNil(detector, "Detector should initialize without error")
    }

    // MARK: - Helpers

    private func createMockObservation(
        topLeft: CGPoint,
        topRight: CGPoint,
        bottomRight: CGPoint,
        bottomLeft: CGPoint
    ) -> VNRectangleObservation? {
        // VNRectangleObservation(requestRevision:topLeft:bottomLeft:bottomRight:topRight:)
        // is available on iOS 17+
        return VNRectangleObservation(
            requestRevision: VNDetectRectanglesRequest.currentRevision,
            topLeft: topLeft,
            bottomLeft: bottomLeft,
            bottomRight: bottomRight,
            topRight: topRight
        )
    }
}
