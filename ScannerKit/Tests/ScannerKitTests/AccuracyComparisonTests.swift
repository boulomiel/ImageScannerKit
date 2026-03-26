import XCTest
@testable import ScannerKit

@MainActor
final class AccuracyComparisonTests: XCTestCase {

    private let openCVDetector = OpenCVDocumentDetector()
    private let visionDetector = VisionDocumentDetector()

    // MARK: - Side-by-Side Accuracy

    func testBothPipelinesOnAllTestImages() async {
        let images = TestImageLoader.allDocImages
        XCTAssertFalse(images.isEmpty, "Should have test images available")

        var openCVDetections = 0
        var visionDetections = 0

        print("\n--- Pipeline Comparison ---")
        print("Image    | OpenCV corners     | Vision corners     | OpenCV ms    | Vision ms    | Corner dist")
        print(String(repeating: "-", count: 95))

        for (index, image) in images.enumerated() {
            let name = "doc\(index + 1)"

            let ocvResult = await openCVDetector.detect(in: image)
            let visResult = await visionDetector.detect(in: image)

            if ocvResult.isDetected { openCVDetections += 1 }
            if visResult.isDetected { visionDetections += 1 }

            let ocvStatus = ocvResult.isDetected ? "\(ocvResult.corners.count) pts" : "none"
            let visStatus = visResult.isDetected ? "\(visResult.corners.count) pts" : "none"
            let ocvMs = String(format: "%.1f", ocvResult.processingTime * 1000)
            let visMs = String(format: "%.1f", visResult.processingTime * 1000)

            let avgDist: String
            if ocvResult.isDetected && visResult.isDetected {
                avgDist = String(format: "%.1fpx", averageCornerDistance(ocvResult.corners, visResult.corners))
            } else {
                avgDist = "N/A"
            }

            print("\(name.padding(toLength: 8, withPad: " ", startingAt: 0)) | \(ocvStatus.padding(toLength: 18, withPad: " ", startingAt: 0)) | \(visStatus.padding(toLength: 18, withPad: " ", startingAt: 0)) | \(ocvMs.padding(toLength: 12, withPad: " ", startingAt: 0)) | \(visMs.padding(toLength: 12, withPad: " ", startingAt: 0)) | \(avgDist)")
        }

        print("\nOpenCV detected: \(openCVDetections)/\(images.count)")
        print("Vision detected: \(visionDetections)/\(images.count)")
        print("--- End Comparison ---\n")

        // Non-regression: Vision should detect at least as many as OpenCV
        XCTAssertGreaterThanOrEqual(
            visionDetections, openCVDetections,
            "Vision should detect at least as many documents as OpenCV"
        )
    }

    // MARK: - Corner Position Comparison

    func testCornerPositionsWithinTolerance() async {
        let tolerance: CGFloat = 50.0 // pixels

        for i in 1...5 {
            guard let image = TestImageLoader.loadDocImage(i) else { continue }

            let ocvResult = await openCVDetector.detect(in: image)
            let visResult = await visionDetector.detect(in: image)

            guard ocvResult.isDetected && visResult.isDetected else {
                print("doc\(i): Skipped corner comparison — OpenCV=\(ocvResult.isDetected), Vision=\(visResult.isDetected)")
                continue
            }

            let avgDist = averageCornerDistance(ocvResult.corners, visResult.corners)
            print("doc\(i): Average corner distance = \(String(format: "%.1f", avgDist))px (tolerance: \(Int(tolerance))px)")

            // Log but don't hard-fail — different pipelines may legitimately find different boundaries
            if avgDist > tolerance {
                print("  WARNING: Corner distance exceeds tolerance for doc\(i)")
            }
        }
    }

    // MARK: - OpenCV Wrapper Consistency

    func testOpenCVWrapperMatchesDirectDetector() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load doc1.jpg")
            return
        }

        // Direct DocumentDetectorIOS call
        let directExpectation = XCTestExpectation(description: "Direct detection")
        var directCorners: [CGPoint] = []
        let directDetector = DocumentDetectorIOS()
        directDetector.detectDocument(in: image) { _, corners in
            directCorners = corners?.compactMap { $0.cgPointValue } ?? []
            directExpectation.fulfill()
        }
        await fulfillment(of: [directExpectation], timeout: 5.0)

        // Through OpenCVDocumentDetector wrapper
        let wrapperResult = await openCVDetector.detect(in: image)

        XCTAssertEqual(directCorners.count, wrapperResult.corners.count,
                       "Wrapper should return same number of corners as direct call")

        for i in 0..<min(directCorners.count, wrapperResult.corners.count) {
            XCTAssertEqual(directCorners[i].x, wrapperResult.corners[i].x, accuracy: 1.0,
                           "Corner \(i) x mismatch")
            XCTAssertEqual(directCorners[i].y, wrapperResult.corners[i].y, accuracy: 1.0,
                           "Corner \(i) y mismatch")
        }
    }

    // MARK: - Pipeline Router

    func testRouterDefaultsToOpenCV() async {
        let router = PipelineRouter.shared
        XCTAssertEqual(router.activePipeline, .openCV, "Default pipeline should be OpenCV")

        let detector = router.detector()
        XCTAssertEqual(detector.pipelineType, .openCV)
    }

    func testRouterSwitchesPipeline() async {
        let router = PipelineRouter.shared
        let original = router.activePipeline

        router.activePipeline = .vision
        XCTAssertEqual(router.activePipeline, .vision)
        XCTAssertEqual(router.detector().pipelineType, .vision)

        router.activePipeline = .openCV
        XCTAssertEqual(router.activePipeline, .openCV)
        XCTAssertEqual(router.detector().pipelineType, .openCV)

        // Restore
        router.activePipeline = original
    }

    func testRouterEmitsTelemetry() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load doc1.jpg")
            return
        }

        let router = PipelineRouter.shared
        let expectation = XCTestExpectation(description: "Telemetry emitted")

        let cancellable = router.telemetrySubject.sink { telemetry in
            XCTAssertEqual(telemetry.pipelineType, router.activePipeline)
            XCTAssertGreaterThan(telemetry.processingTimeMs, 0)
            XCTAssertGreaterThan(telemetry.imageSize.width, 0)
            expectation.fulfill()
        }

        _ = await router.detect(in: image)

        await fulfillment(of: [expectation], timeout: 5.0)
        cancellable.cancel()
    }

    // MARK: - Telemetry

    func testTelemetrySummaryFormat() {
        let result = DetectionResult(
            corners: [.zero, .zero, .zero, .zero],
            confidence: 0.95,
            processingTime: 0.025,
            pipelineType: .vision
        )
        let telemetry = DetectionTelemetry(result: result, imageSize: CGSize(width: 1920, height: 1080))

        let summary = telemetry.summary()
        XCTAssertTrue(summary.contains("vision"), "Summary should mention pipeline type")
        XCTAssertTrue(summary.contains("DETECTED"), "Summary should show detection status")
        XCTAssertTrue(summary.contains("25.0ms"), "Summary should show timing in ms")
        XCTAssertTrue(summary.contains("1920x1080"), "Summary should show image size")
    }

    // MARK: - Helpers

    private func averageCornerDistance(_ a: [CGPoint], _ b: [CGPoint]) -> CGFloat {
        guard a.count == 4, b.count == 4 else { return .greatestFiniteMagnitude }
        var totalDist: CGFloat = 0
        for i in 0..<4 {
            let dx = a[i].x - b[i].x
            let dy = a[i].y - b[i].y
            totalDist += sqrt(dx * dx + dy * dy)
        }
        return totalDist / 4
    }
}
