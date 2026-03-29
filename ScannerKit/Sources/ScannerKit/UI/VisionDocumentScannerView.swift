import SwiftUI
import Combine
import ImageScannerKit

public struct VisionDocumentScannerView: ImageScannerViewProtocol {

    @Environment(\.cameraHandler) private var cameraViewHandler
    @Environment(\.cameraEvent) private var snappedEvent
    @State private var flow: Flow = .camera
    @State private var vector: AnimatableVector = .zero
    @State private var scaleX: Double = 0.0
    @State private var scaleY: Double = 0.0
    @State private var geoSize: CGSize = .zero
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
                cameraViewHandler.stopCamera?()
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
                            cameraViewHandler.startCamera?()
                        }
                    }
            case .detected(let snapped, let cropped):
                detectedView(snapped: snapped, cropped: cropped)
            case .snap(let snapped):
                detectedView(
                    snapped: snapped,
                    cropped: Snapped(cgImage: snapped.crop(), points: snapped.points)
                )
                .onAppear {
                    cameraViewHandler.stopCamera?()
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
                if let visionHandler = cameraViewHandler as? VisionCameraViewHandler {
                    VisionCameraPreview(session: visionHandler.captureSession)
                        .ignoresSafeArea()
                }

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
        guard let visionHandler = cameraViewHandler as? VisionCameraViewHandler else { return }

        // Wire the shared cameraEvent so snap/detected flow transitions work
        visionHandler.cameraEvent = snappedEvent

        visionHandler.DocumentDetected = { points, image in
            let pts = points.map { $0.cgPointValue }

            onDocumentDetected(points, image)

            guard geoSize != .zero, visionHandler.cameraResolution != .zero else { return }

            let sx = geoSize.width / visionHandler.cameraResolution.width
            let sy = geoSize.height / visionHandler.cameraResolution.height

            scaleX = sx
            scaleY = sy

            withAnimation(.interactiveSpring(duration: 0.5)) {
                var v = AnimatableVector.zero
                v.values = [
                    pts[0].x * sx, pts[0].y * sy,
                    pts[1].x * sx, pts[1].y * sy,
                    pts[2].x * sx, pts[2].y * sy,
                    pts[3].x * sx, pts[3].y * sy,
                ]
                vector = v
            }
        }
    }
}
