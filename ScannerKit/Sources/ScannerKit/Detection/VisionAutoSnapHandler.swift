import UIKit

@Observable
@MainActor
public final class VisionAutoSnapHandler {

    public struct Config: Sendable {
        public var frameBufferSize: Int
        public var varianceTolerance: Double

        public init(frameBufferSize: Int = 60, varianceTolerance: Double = 0.1) {
            self.frameBufferSize = frameBufferSize
            self.varianceTolerance = varianceTolerance
        }

        public init(from detectionConfig: DetectionConfiguration) {
            self.frameBufferSize = Int(detectionConfig.autoSnapFrameBufferSize)
            self.varianceTolerance = detectionConfig.autoSnapVarianceTolerance
        }
    }

    public let config: Config
    public var onSnap: ((_ corners: [CGPoint], _ image: UIImage) -> Void)?
    public var isEnabled: Bool = true

    private var buffer: [(corners: [CGPoint], image: UIImage)] = []

    public init(config: Config = .init()) {
        self.config = config
    }

    public func addDetection(corners: [CGPoint], image: UIImage) {
        guard isEnabled, corners.count == 4 else { return }

        buffer.append((corners: corners, image: image))

        if buffer.count >= config.frameBufferSize {
            if validateStability() {
                let lastCorners = buffer[buffer.count - 1].corners
                let lastImage = buffer[buffer.count - 1].image
                reset()
                onSnap?(lastCorners, lastImage)
            } else {
                // Slide window: remove oldest frame
                buffer.removeFirst()
            }
        }
    }

    public func reset() {
        buffer.removeAll()
    }

    private func validateStability() -> Bool {
        let tolerance = config.varianceTolerance

        // Transpose: group by corner index across all frames
        for cornerIndex in 0..<4 {
            var xValues: [Double] = []
            var yValues: [Double] = []

            for frame in buffer {
                xValues.append(frame.corners[cornerIndex].x)
                yValues.append(frame.corners[cornerIndex].y)
            }

            guard let minX = xValues.min(), minX > 0,
                  let minY = yValues.min(), minY > 0 else { continue }

            let avgX = xValues.reduce(0, +) / Double(xValues.count)
            let avgY = yValues.reduce(0, +) / Double(yValues.count)

            if avgX > minX * (1 + tolerance) || avgY > minY * (1 + tolerance) {
                return false
            }
        }

        return true
    }
}
