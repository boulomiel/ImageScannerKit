import AVFoundation
import Combine
import UIKit
import ImageScannerKit

/// Vision-pipeline equivalent of `CameraView.CameraViewHandler`.
///
/// Conforms to `CameraViewAction` (`CameraHandlerFrameHolder & CameraHandlerDelegate`)
/// so it can be injected into the environment via `\.cameraHandler` and respond to the same
/// events as the OpenCV handler: `startCamera`, `stopCamera`, `snap`, `setFlashEnabled`,
/// `setAutoDetectionEnabled`.
@MainActor
public final class VisionCameraViewHandler: NSObject, CameraViewAction {

    /// Unused by the Vision pipeline (preview uses `AVCaptureVideoPreviewLayer`),
    /// but required by the `CameraHandlerFrameHolder` protocol.
    public var frameView: UIImageView = .init(image: nil)

    public var DocumentDetected: (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in }
    public var DocumentSnapped: (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in }
    public var moreDetectionActions: [(_ points: [NSValue], _ uiImage: UIImage) -> Void] = []
    public var moreSnappedActions: [(_ points: [NSValue], _ uiImage: UIImage) -> Void] = []

    public let cameraManager = VisionCameraManager()
    public let autoSnapHandler = VisionAutoSnapHandler()
    private let frameDetector = VisionFrameDetector()

    /// The subject used to broadcast flow transitions (`.camera`, `.detected`, `.snap`, `.perspective`).
    /// Set by the view or coordinator that owns this handler — typically via `\.cameraEvent` environment.
    public var cameraEvent: CurrentValueSubject<Flow, Never>?

    private var lastDetectedCorners: [NSValue] = []
    private var isAutoDetectionEnabled = true

    public var captureSession: AVCaptureSession { cameraManager.captureSession }
    public var cameraResolution: CGSize { cameraManager.cameraResolution }

    public override init() {
        super.init()
        configurePipeline()
    }

    public init(cameraEvent: CurrentValueSubject<Flow, Never>) {
        self.cameraEvent = cameraEvent
        super.init()
        configurePipeline()
    }

    // MARK: - Pipeline Setup

    private func configurePipeline() {
        cameraManager.configure()
        
        cameraManager.onSnapReceived = { [weak self] pixelBuffer in
            guard let self else { return }
            guard let result = self.frameDetector.detect(in: pixelBuffer) else { return }
            Task { @MainActor in
                self.handleAutoSnap(corners: result.corners, image: result.frameImage)
            }
        }

        cameraManager.onFrameReceived = { [weak self] pixelBuffer in
            guard let self else { return }
            guard let result = self.frameDetector.detect(in: pixelBuffer) else { return }

            Task { @MainActor [weak self] in
                self?.handleDetection(result)
            }
        }

        autoSnapHandler.onSnap = { [weak self] corners, image in
            Task { @MainActor [weak self] in
                self?.handleAutoSnap(corners: corners, image: image)
            }
        }
    }

    private func handleDetection(_ result: FrameDetectionResult) {
        let nsValues = result.corners.map { NSValue(cgPoint: $0) }
        lastDetectedCorners = nsValues

        DocumentDetected(nsValues, result.frameImage)
        moreDetectionActions.forEach { $0(nsValues, result.frameImage) }

        if isAutoDetectionEnabled {
            autoSnapHandler.addDetection(corners: result.corners, image: result.frameImage)
        }
    }

    private func handleAutoSnap(corners: [CGPoint], image: UIImage) {
        guard let cgImage = image.cgImage else { return }
        let nsValues = corners.map { NSValue(cgPoint: $0) }

        isAutoDetectionEnabled = false

        DocumentSnapped(nsValues, image)
        moreSnappedActions.forEach { $0(nsValues, image) }

        let snapped = Snapped(cgImage: cgImage, points: nsValues)
        let cropped = Snapped(cgImage: snapped.crop(), points: nsValues)
        cameraEvent?.send(.detected(snapped: snapped, cropped: cropped))
        
        isAutoDetectionEnabled = true
    }

    public func snap() {
        cameraManager.snapCurrentFrame()
    }

    public func onDocumentDetected(_ points: [Any]!, andImage uiImage: UIImage!) {
        let nsValues = (points ?? []).compactMap { $0 as? NSValue }
        DocumentDetected(nsValues, uiImage ?? UIImage())
        moreDetectionActions.forEach { $0(nsValues, uiImage ?? UIImage()) }
    }

    // MARK: - CameraHandlerDelegate — Optional

    public func startCamera() {
        cameraManager.startCamera()
    }

    public func stopCamera() {
        cameraManager.stopCamera()
    }

    public func setFlashEnabled(_ isEnabled: Bool) {
        cameraManager.toggleFlash(isEnabled)
    }

    public func setAutoDetectionEnabled(_ isEnabled: Bool) {
        isAutoDetectionEnabled = isEnabled
        autoSnapHandler.isEnabled = isEnabled
        if isEnabled {
            autoSnapHandler.reset()
        }
    }

    public func setUIDetectionEnabled(_ isEnabled: Bool) {
        // Vision overlay is managed by VisionDocumentScannerView directly
    }

    public func onDocumentSnapped(_ points: [Any]!, andImage uiImage: UIImage!) {
        setAutoDetectionEnabled(false)
        let nsValues = (points ?? []).compactMap { $0 as? NSValue }
        DocumentSnapped(nsValues, uiImage ?? UIImage())
        moreSnappedActions.forEach { $0(nsValues, uiImage ?? UIImage()) }
    }
}
