import AVFoundation
import UIKit

@Observable
@MainActor
public final class VisionCameraManager: NSObject {

    nonisolated(unsafe) public private(set) var captureSession = AVCaptureSession()
    public private(set) var cameraResolution: CGSize = .zero

    nonisolated(unsafe) public var onFrameReceived: ((CVPixelBuffer) -> Void)?
    /// Called exactly once on the frame queue when a manual snap is requested.
    /// Receives a `UIImage` rendered from the pixel buffer (safe to hold beyond the callback).
    nonisolated(unsafe) public var onSnapReceived: ((CVPixelBuffer) -> Void)?
    nonisolated(unsafe) private var onSnapRequest: (() -> Void)?

    nonisolated(unsafe) private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.scanbee.vision.session")
    private let frameQueue = DispatchQueue(label: "com.scanbee.vision.frame")
    private var isConfigured = false
    private let ciContext = CIContext()

    public func configure() {
        guard !isConfigured else { return }
        isConfigured = true

        sessionQueue.async { [weak self] in
            self?.setupSession()
        }
    }

    private nonisolated func setupSession() {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .hd1920x1080

        setupBackCamera()
        configureVideoOutput()
        setupCameraOrientation()
        storeResolution()
    }
    
    nonisolated private func setupBackCamera() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            captureSession.commitConfiguration()
            return
        }

        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        }
    }
    
    nonisolated private func configureVideoOutput() {
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.setSampleBufferDelegate(self, queue: frameQueue)

        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
    }
    
    nonisolated private func setupCameraOrientation() {
        if let connection = videoOutput.connection(with: .video) {
            connection.videoRotationAngle = 90
        }
        captureSession.commitConfiguration()
    }
    
    nonisolated private func storeResolution() {
        Task { @MainActor [weak self] in
            self?.cameraResolution = CGSize(width: 1080, height: 1920)
        }
    }

    public func startCamera() {
        sessionQueue.async { [weak self] in
            guard let self, !self.captureSession.isRunning else { return }
            self.captureSession.startRunning()
        }
    }

    public func stopCamera() {
        sessionQueue.async { [weak self] in
            guard let self, self.captureSession.isRunning else { return }
            self.captureSession.stopRunning()
        }
    }

    public func toggleFlash(_ enabled: Bool) {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              device.hasTorch else { return }
        try? device.lockForConfiguration()
        device.torchMode = enabled ? .on : .off
        device.unlockForConfiguration()
    }

    public func snapCurrentFrame() {
        print(onSnapRequest == nil , onSnapReceived == nil)
        frameQueue.async { [weak self] in
            self?.onSnapRequest?()
        }
    }
}

extension VisionCameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated public func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        onSnapRequest = { [weak self] in
            self?.onSnapReceived?(pixelBuffer)
        }
        onFrameReceived?(pixelBuffer)
    }
}
