import XCTest
@testable import ScannerKit
import ImageScannerKit

@MainActor
final class DocumentDetectionTests: XCTestCase {

    func testDetectDocumentInCleanImage() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load test image doc1.jpg")
            return
        }

        let detector = DocumentDetectorIOS()
        let expectation = XCTestExpectation(description: "Document detection completes")

        detector.detectDocument(in: image) { processedImage, corners in
            XCTAssertNotNil(processedImage)
            if let corners = corners as? [NSValue], !corners.isEmpty {
                XCTAssertEqual(corners.count, 4, "Should detect 4 corners")
                let isValid = DetectionResultValidator.isValidQuadrilateral(
                    corners: corners,
                    imageSize: image.size
                )
                XCTAssertTrue(isValid, "Detected corners should form a valid quadrilateral")
            }
            expectation.fulfill()
        }

        await fulfillment(of: [expectation], timeout: 5.0)
    }

    func testDefaultConfigMatchesNoConfig() async {
        guard let image = TestImageLoader.loadDocImage(2) else {
            XCTFail("Failed to load test image doc2.jpg")
            return
        }

        let detector = DocumentDetectorIOS()

        // Run detection without config
        let noConfigExpectation = XCTestExpectation(description: "No-config detection")
        var cornersNoConfig: [NSValue]?

        detector.detectDocument(in: image) { _, corners in
            cornersNoConfig = corners as? [NSValue]
            noConfigExpectation.fulfill()
        }
        await fulfillment(of: [noConfigExpectation], timeout: 5.0)

        // Run detection with default config
        let configExpectation = XCTestExpectation(description: "With-config detection")
        var cornersWithConfig: [NSValue]?
        let config = ISKDetectionConfig.default()

        detector.detectDocument(in: image, with: config) { _, corners in
            cornersWithConfig = corners as? [NSValue]
            configExpectation.fulfill()
        }
        await fulfillment(of: [configExpectation], timeout: 5.0)

        // Both should produce the same result
        XCTAssertEqual(cornersNoConfig?.count, cornersWithConfig?.count,
                       "Default config and no-config should produce same corner count")

        if let nc = cornersNoConfig, let wc = cornersWithConfig, nc.count == wc.count {
            for i in 0..<nc.count {
                let p1 = nc[i].cgPointValue
                let p2 = wc[i].cgPointValue
                XCTAssertEqual(p1.x, p2.x, accuracy: 1.0, "X mismatch at \(i)")
                XCTAssertEqual(p1.y, p2.y, accuracy: 1.0, "Y mismatch at \(i)")
            }
        }
    }

    func testNoDetectionForSolidColorImage() async {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 640, height: 480))
        let solidImage = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 640, height: 480))
        }

        let detector = DocumentDetectorIOS()
        let expectation = XCTestExpectation(description: "Solid image detection")

        detector.detectDocument(in: solidImage) { _, corners in
            let cornerArray = corners as? [NSValue] ?? []
            XCTAssertTrue(cornerArray.isEmpty, "Solid color image should not produce detected corners")
            expectation.fulfill()
        }

        await fulfillment(of: [expectation], timeout: 5.0)
    }
}
