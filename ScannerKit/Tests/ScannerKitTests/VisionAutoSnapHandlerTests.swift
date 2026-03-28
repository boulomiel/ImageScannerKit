import XCTest
@testable import ScannerKit

@MainActor
final class VisionAutoSnapHandlerTests: XCTestCase {

    // MARK: - Helpers

    private func stableCorners() -> [CGPoint] {
        [
            CGPoint(x: 100, y: 100),
            CGPoint(x: 900, y: 100),
            CGPoint(x: 900, y: 1800),
            CGPoint(x: 100, y: 1800)
        ]
    }

    private func unstableCorners(offset: Double) -> [CGPoint] {
        [
            CGPoint(x: 100 + offset, y: 100 + offset),
            CGPoint(x: 900 - offset, y: 100 + offset),
            CGPoint(x: 900 + offset, y: 1800 - offset),
            CGPoint(x: 100 - offset, y: 1800 + offset)
        ]
    }

    private func dummyImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100))
        return renderer.image { ctx in
            UIColor.gray.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
        }
    }

    // MARK: - Tests

    func testSnapTriggersAfterStableFrames() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 5, varianceTolerance: 0.1))
        let image = dummyImage()
        let corners = stableCorners()

        let expectation = expectation(description: "snap triggered")
        handler.onSnap = { snappedCorners, snappedImage in
            XCTAssertEqual(snappedCorners.count, 4)
            expectation.fulfill()
        }

        for _ in 0..<5 {
            handler.addDetection(corners: corners, image: image)
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testNoSnapWithUnstableFrames() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 5, varianceTolerance: 0.01))
        let image = dummyImage()

        var snapCalled = false
        handler.onSnap = { _, _ in
            snapCalled = true
        }

        // Add frames with large variance
        for i in 0..<10 {
            let offset = Double(i) * 50
            handler.addDetection(corners: unstableCorners(offset: offset), image: image)
        }

        XCTAssertFalse(snapCalled, "Snap should not trigger with unstable corners")
    }

    func testResetClearsBuffer() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 5))
        let image = dummyImage()
        let corners = stableCorners()

        // Add 3 frames then reset
        for _ in 0..<3 {
            handler.addDetection(corners: corners, image: image)
        }
        handler.reset()

        var snapCalled = false
        handler.onSnap = { _, _ in
            snapCalled = true
        }

        // Add 2 more — total should be 2, not 5
        for _ in 0..<2 {
            handler.addDetection(corners: corners, image: image)
        }

        XCTAssertFalse(snapCalled, "Buffer should have been reset; snap should not trigger")
    }

    func testCustomConfigFromDetectionConfiguration() {
        let detectionConfig = DetectionConfiguration(
            autoSnapFrameBufferSize: 3,
            autoSnapVarianceTolerance: 0.2
        )
        let config = VisionAutoSnapHandler.Config(from: detectionConfig)

        XCTAssertEqual(config.frameBufferSize, 3)
        XCTAssertEqual(config.varianceTolerance, 0.2, accuracy: 0.001)
    }

    func testIgnoresInvalidCornerCount() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 3))
        let image = dummyImage()

        var snapCalled = false
        handler.onSnap = { _, _ in
            snapCalled = true
        }

        // Add detections with only 3 corners (invalid)
        let badCorners = [CGPoint(x: 100, y: 100), CGPoint(x: 900, y: 100), CGPoint(x: 900, y: 1800)]
        for _ in 0..<5 {
            handler.addDetection(corners: badCorners, image: image)
        }

        XCTAssertFalse(snapCalled, "Should ignore detections with != 4 corners")
    }

    func testDisabledHandlerDoesNotSnap() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 3))
        let image = dummyImage()
        let corners = stableCorners()

        handler.isEnabled = false

        var snapCalled = false
        handler.onSnap = { _, _ in
            snapCalled = true
        }

        for _ in 0..<5 {
            handler.addDetection(corners: corners, image: image)
        }

        XCTAssertFalse(snapCalled, "Disabled handler should not trigger snap")
    }

    func testSnapResetsBufferAfterTrigger() {
        let handler = VisionAutoSnapHandler(config: .init(frameBufferSize: 3))
        let image = dummyImage()
        let corners = stableCorners()

        var snapCount = 0
        handler.onSnap = { _, _ in
            snapCount += 1
        }

        // First snap
        for _ in 0..<3 {
            handler.addDetection(corners: corners, image: image)
        }

        XCTAssertEqual(snapCount, 1)

        // Second snap — buffer was reset, need 3 more frames
        for _ in 0..<3 {
            handler.addDetection(corners: corners, image: image)
        }

        XCTAssertEqual(snapCount, 2)
    }
}
