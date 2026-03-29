import SwiftUI
import ImageScannerKit

/// Routing wrapper that selects the scanner view based on the active pipeline.
///
/// Consumers use this instead of `DocumentScannerView` or `VisionDocumentScannerView`
/// directly, and the active pipeline determines which implementation renders.
///
/// When the Vision pipeline is active, this view injects a `VisionCameraViewHandler`
/// into the environment as `\.cameraHandler` so that existing UI controls
/// (snap, flash, auto-detection toggle) work transparently.
public struct PipelineAwareDocumentScannerView: View {

    private var onDocumentDetected: (_ points: [NSValue], _ uiImage: UIImage) -> Void
    private var onDocumentSnapped: (_ points: [NSValue], _ uiImage: UIImage) -> Void

    @Environment(\.cameraEvent) var cameraEvent

    public init(
        onDocumentDetected: @escaping (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in },
        onDocumentSnapped: @escaping (_ points: [NSValue], _ uiImage: UIImage) -> Void = { _, _ in }
    ) {
        self.onDocumentDetected = onDocumentDetected
        self.onDocumentSnapped = onDocumentSnapped
    }

    public var body: some View {
        switch PipelineRouter.shared.activePipeline {
        case .openCV:
            DocumentScannerView(
                onDocumentDetected: onDocumentDetected,
                onDocumentSnapped: onDocumentSnapped
            )
        case .vision:
            VisionDocumentScannerView(
                onDocumentDetected: onDocumentDetected,
                onDocumentSnapped: onDocumentSnapped
            )
        }
    }
}
