import XCTest
@testable import ScannerKit

@MainActor
final class VisionDetectionTests: XCTestCase {

    private let detector = VisionDocumentDetector()

    // MARK: - Detection

    func testVisionDetectsDocumentInCleanImage() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load doc1.jpg")
            return
        }

        let result = await detector.detect(in: image)

        XCTAssertTrue(result.isDetected, "Vision should detect a document in doc1.jpg")
        XCTAssertEqual(result.corners.count, 4, "Should return exactly 4 corners")
        XCTAssertEqual(result.pipelineType, .vision)
        XCTAssertGreaterThan(result.confidence, 0, "Confidence should be positive")
        XCTAssertGreaterThan(result.processingTime, 0, "Processing time should be recorded")
    }

    func testVisionHandlesSolidImageWithoutCrash() async {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 640, height: 480))
        let solidImage = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 640, height: 480))
        }

        let result = await detector.detect(in: solidImage)

        // Vision may detect the full frame as a "document" on uniform backgrounds.
        // The key assertions: no crash, correct pipeline type, and valid result shape.
        XCTAssertEqual(result.pipelineType, .vision)
        if result.isDetected {
            XCTAssertEqual(result.corners.count, 4)
        }
    }

    func testVisionDetectsMultipleTestImages() async {
        let images = TestImageLoader.allDocImages
        XCTAssertFalse(images.isEmpty, "Should have test images available")

        var detectedCount = 0
        for (index, image) in images.enumerated() {
            let result = await detector.detect(in: image)
            if result.isDetected {
                detectedCount += 1
            }
            print("Vision doc\(index + 1): detected=\(result.isDetected), confidence=\(String(format: "%.2f", result.confidence)), time=\(String(format: "%.1f", result.processingTime * 1000))ms")
        }

        XCTAssertGreaterThan(detectedCount, 0, "Vision should detect at least one document across test images")
    }

    // MARK: - Coordinate Normalization

    func testVisionCornersAreInPixelCoordinates() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load doc1.jpg")
            return
        }

        let result = await detector.detect(in: image)
        guard result.isDetected else {
            XCTFail("Vision did not detect document — cannot validate coordinates")
            return
        }

        let imageSize = CGSize(
            width: CGFloat(image.cgImage!.width),
            height: CGFloat(image.cgImage!.height)
        )

        for (i, corner) in result.corners.enumerated() {
            XCTAssertGreaterThanOrEqual(corner.x, 0, "Corner \(i) x should be >= 0")
            XCTAssertGreaterThanOrEqual(corner.y, 0, "Corner \(i) y should be >= 0")
            XCTAssertLessThanOrEqual(corner.x, imageSize.width, "Corner \(i) x should be <= image width")
            XCTAssertLessThanOrEqual(corner.y, imageSize.height, "Corner \(i) y should be <= image height")
        }
    }

    // MARK: - Protocol Conformance

    func testVisionDetectorConformsToProtocol() async {
        let abstractDetector: any DocumentDetecting = detector
        XCTAssertEqual(abstractDetector.pipelineType, .vision)

        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load doc1.jpg")
            return
        }

        let result = await abstractDetector.detect(in: image)
        XCTAssertEqual(result.pipelineType, .vision)
    }
}
