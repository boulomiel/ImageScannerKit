import XCTest
@testable import ScannerKit
import ImageScannerKit

@MainActor
final class ConfigParameterEffectTests: XCTestCase {

    func testPolygonMinAreaAffectsDetection() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load test image doc1.jpg")
            return
        }

        let detector = DocumentDetectorIOS()

        // Very restrictive config — require 90% of image area
        let restrictiveConfig = DetectionConfiguration(
            polygonMinAreaThreshold: 0.9
        ).toObjC()

        let restrictiveExpectation = XCTestExpectation(description: "Restrictive detection")
        var cornersRestricted: [NSValue]?
        detector.detectDocument(in: image, with: restrictiveConfig) { _, corners in
            cornersRestricted = corners as? [NSValue]
            restrictiveExpectation.fulfill()
        }
        await fulfillment(of: [restrictiveExpectation], timeout: 5.0)

        // Very permissive config — require only 1% of image area
        let permissiveConfig = DetectionConfiguration(
            polygonMinAreaThreshold: 0.01
        ).toObjC()

        let permissiveExpectation = XCTestExpectation(description: "Permissive detection")
        var cornersPermissive: [NSValue]?
        detector.detectDocument(in: image, with: permissiveConfig) { _, corners in
            cornersPermissive = corners as? [NSValue]
            permissiveExpectation.fulfill()
        }
        await fulfillment(of: [permissiveExpectation], timeout: 5.0)

        let restrictedCount = cornersRestricted?.count ?? 0
        let permissiveCount = cornersPermissive?.count ?? 0
        XCTAssertGreaterThanOrEqual(permissiveCount, restrictedCount,
                                    "Permissive config should detect at least as much as restrictive")
    }

    func testExtremeThresholdDoesNotCrash() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load test image doc1.jpg")
            return
        }

        let detector = DocumentDetectorIOS()

        // Zero threshold
        let zeroConfig = DetectionConfiguration(
            thresholdValue: 0.0,
            cannyLow: 0.0,
            cannyHigh: 0.0
        ).toObjC()

        let zeroExpectation = XCTestExpectation(description: "Zero threshold detection")
        detector.detectDocument(in: image, with: zeroConfig) { _, _ in
            zeroExpectation.fulfill()
        }
        await fulfillment(of: [zeroExpectation], timeout: 5.0)

        // Max threshold
        let maxConfig = DetectionConfiguration(
            thresholdValue: 255.0,
            cannyLow: 200.0,
            cannyHigh: 255.0
        ).toObjC()

        let maxExpectation = XCTestExpectation(description: "Max threshold detection")
        detector.detectDocument(in: image, with: maxConfig) { _, _ in
            maxExpectation.fulfill()
        }
        await fulfillment(of: [maxExpectation], timeout: 5.0)
    }

    func testExtremeBlurDoesNotCrash() async {
        guard let image = TestImageLoader.loadDocImage(1) else {
            XCTFail("Failed to load test image doc1.jpg")
            return
        }

        let detector = DocumentDetectorIOS()

        // Minimum blur (1x1)
        let minBlurConfig = DetectionConfiguration(
            blurKernelWidth: 1,
            blurKernelHeight: 1
        ).toObjC()

        let minExpectation = XCTestExpectation(description: "Min blur detection")
        detector.detectDocument(in: image, with: minBlurConfig) { _, _ in
            minExpectation.fulfill()
        }
        await fulfillment(of: [minExpectation], timeout: 5.0)

        // Large blur
        let largeBlurConfig = DetectionConfiguration(
            blurKernelWidth: 31,
            blurKernelHeight: 31
        ).toObjC()

        let largeExpectation = XCTestExpectation(description: "Large blur detection")
        detector.detectDocument(in: image, with: largeBlurConfig) { _, _ in
            largeExpectation.fulfill()
        }
        await fulfillment(of: [largeExpectation], timeout: 5.0)
    }
}
