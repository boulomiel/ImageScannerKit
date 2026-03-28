import SwiftUI
import Combine
import ImageScannerKit

public struct VisionDocumentScannerView: ImageScannerViewProtocol {

    @Environment(\.cameraEvent) private var snappedEvent
    @State private var flow: Flow = .camera
    @State private var vector: AnimatableVector = .zero
    @State private var scaleX: Double = 0.0
    @State private var scaleY: Double = 0.0
    @State private var geoSize: CGSize = .zero
    @State private var cameraManager = VisionCameraManager()
    @State private var frameDetector = VisionFrameDetector()
    @State private var autoSnapHandler = VisionAutoSnapHandler()
    @State private var canSnap = true
    @Namespace private var perspective

    public var onDocumentDetected: (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in }
    public var onDocumentSnapped: (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in }

    public init(
        onDocumentDetected: @escaping (_: [NSValue], _: UIImage) -> Void = { _, _ in },
        onDocumentSnapped: @escaping (_: [NSValue], _: UIImage) -> Void = { _, _ in }
    ) {
        self.onDocumentDetected = onDocumentDetected
        self.onDocumentSnapped = onDocumentSnapped
    }

    public init() {}

    // MARK: - Body

    public var body: some View {
#if targetEnvironment(simulator)
        ContentUnavailableView("Run the camera template on a device", systemImage: "camera")
#else
        contentAvailable()
            .onDisappear {
                cameraManager.stopCamera()
            }
            .onReceive(snappedEvent) { newFlow in
                withAnimation {
                    flow = newFlow
                }
            }
#endif
    }

    // MARK: - Content

    @ViewBuilder
    private func contentAvailable() -> some View {
        VStack {
            switch flow {
            case .camera:
                scanView()
                    .onAppear {
                        configurePipeline()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                            cameraManager.startCamera()
                        }
                    }
            case .detected(let snapped, let cropped):
                detectedView(snapped: snapped, cropped: cropped)
                    .onAppear {
                        canSnap = false
                    }
                    .onDisappear {
                        canSnap = true
                    }
            case .snap(let snapped):
                detectedView(
                    snapped: snapped,
                    cropped: Snapped(cgImage: snapped.crop(), points: snapped.points)
                )
                .onAppear {
                    self.cameraManager.stopCamera()
                }
            case .perspective(let image):
                perspectiveView(image: image)
            @unknown default:
                ContentUnavailableView("Unsupported flow", systemImage: "exclamationmark.triangle")
            }
        }
    }

    // MARK: - Scan View

    private func scanView() -> some View {
        GeometryReader { geo in
            ZStack {
                VisionCameraPreview(session: cameraManager.captureSession)
                    .ignoresSafeArea()

                DocumentShape(vector: vector)
                    .stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8]))
            }
            .onAppear {
                geoSize = geo.size
            }
            .onChange(of: geo.size) { _, newSize in
                geoSize = newSize
            }
        }
    }

    // MARK: - Detected View

    private func detectedView(snapped: Snapped, cropped: Snapped) -> some View {
        LightScannerAnimatedView {
            ImageLayer(snappedEvent: snappedEvent, snapped: snapped)
        }
        .overlay {
            ImageLayer(snappedEvent: snappedEvent, snapped: cropped)
                .shadow(radius: 8)
        }
        .matchedGeometryEffect(id: "P", in: perspective)
        .onTapGesture {
            snappedEvent.send(.camera)
        }
    }

    // MARK: - Perspective View

    private func perspectiveView(image: Snapped) -> some View {
        ImageLayer(snappedEvent: snappedEvent, snapped: image)
            .matchedGeometryEffect(id: "P", in: perspective)
    }

    // MARK: - Pipeline Wiring

    private func configurePipeline() {
        cameraManager.configure()
        cameraManager.onFrameReceived = { [frameDetector] pixelBuffer in
            guard let result = frameDetector.detect(in: pixelBuffer) else { return }

            Task { @MainActor in
                guard canSnap else { return }
                handleDetection(result)
            }
        }

        autoSnapHandler.onSnap = { [snappedEvent, autoSnapHandler] corners, image in
            Task { @MainActor in
                guard let cgImage = image.cgImage else { return }
                let nsValues = corners.map { NSValue(cgPoint: $0) }
                let snapped = Snapped(cgImage: cgImage, points: nsValues)
                let cropped = Snapped(cgImage: snapped.crop(), points: nsValues)
                snappedEvent.send(.detected(snapped: snapped, cropped: cropped))
            }
        }
    }

    private func handleDetection(_ result: FrameDetectionResult) {
        let corners = result.corners
        let nsValues = corners.map { NSValue(cgPoint: $0) }

        onDocumentDetected(nsValues, result.frameImage)

        guard geoSize != .zero, cameraManager.cameraResolution != .zero else { return }

        let sx = geoSize.width / cameraManager.cameraResolution.width
        let sy = geoSize.height / cameraManager.cameraResolution.height

        scaleX = sx
        scaleY = sy

        withAnimation(.interactiveSpring(duration: 0.5)) {
            var v = AnimatableVector.zero
            v.values = [
                corners[0].x * sx, corners[0].y * sy,
                corners[1].x * sx, corners[1].y * sy,
                corners[2].x * sx, corners[2].y * sy,
                corners[3].x * sx, corners[3].y * sy,
            ]
            vector = v
        }

        autoSnapHandler.addDetection(corners: corners, image: result.frameImage)
    }
}
