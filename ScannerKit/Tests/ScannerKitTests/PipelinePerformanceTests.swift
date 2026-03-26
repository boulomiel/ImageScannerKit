import XCTest
@testable import ScannerKit
import ImageScannerKit

@MainActor
final class PipelinePerformanceTests: XCTestCase {

    func testDetectionCompletesWithin500ms() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load test image doc1.jpg")
            return
        }

        let detector = DocumentDetectorIOS()
        let expectation = XCTestExpectation(description: "Detection completes")
        let start = CFAbsoluteTimeGetCurrent()

        detector.detectDocument(in: image) { _, _ in
            expectation.fulfill()
        }

        await fulfillment(of: [expectation], timeout: 5.0)
        let elapsed = CFAbsoluteTimeGetCurrent() - start
        XCTAssertLessThan(elapsed, 0.5, "Detection took \(elapsed)s, expected < 0.5s")
    }

    func testBaselineDetectionLatency() async {
        let images = TestImageLoader.allDocImages
        guard !images.isEmpty else {
            XCTFail("No test images found")
            return
        }

        let detector = DocumentDetectorIOS()

        for (index, image) in images.enumerated() {
            let expectation = XCTestExpectation(description: "Detection for doc\(index + 1)")
            let start = CFAbsoluteTimeGetCurrent()

            detector.detectDocument(in: image) { _, _ in
                expectation.fulfill()
            }

            await fulfillment(of: [expectation], timeout: 5.0)
            let elapsed = CFAbsoluteTimeGetCurrent() - start
            print("doc\(index + 1).jpg: \(String(format: "%.3f", elapsed))s (\(Int(image.size.width))x\(Int(image.size.height)))")
            XCTAssertLessThan(elapsed, 2.0, "Detection for doc\(index + 1) exceeds 2s limit")
        }
    }
}
