//
//  Snapped.swift
//  ImageScannerKit
//
//  Created by Ruben Mimoun on 16/03/2025.
//

import UIKit

public struct Snapped: Identifiable {
    public let id: UUID = .init()
    public let cgImage: CGImage
    public let points: [Any]
    
    public init(cgImage: CGImage, points: [Any]) {
        self.cgImage = cgImage
        self.points = points
    }
    
    var pointNSValues: [NSValue] {
        points.map { $0 as! NSValue }
    }
    
    public func crop() -> CGImage {
        autoreleasepool {
            let image = UIImage(cgImage: cgImage)
            return image.crop(pointNSValues).cgImage!
        }
    }
    
    public func perspectiveTransformed() -> CGImage {
        autoreleasepool {
            let image = UIImage(cgImage: cgImage)
            let cropped = UIImage(cgImage: crop())
            let destination = destinationImage(from: pointNSValues)
            return image.perspectiveTransform(pointNSValues, with: cropped, toDestination: destination).cgImage!
        }
    }

    /// Compute a blank destination image whose dimensions match the detected document's
    /// natural aspect ratio. Corner order: TL, TR, BR, BL.
    private func destinationImage(from nsValues: [NSValue]) -> UIImage {
        let pts = nsValues.map { $0.cgPointValue }
        guard pts.count == 4 else {
            return UIImage(cgImage: cgImage)
        }
        let tl = pts[0], tr = pts[1], br = pts[2], bl = pts[3]
        let topWidth    = hypot(tr.x - tl.x, tr.y - tl.y)
        let bottomWidth = hypot(br.x - bl.x, br.y - bl.y)
        let leftHeight  = hypot(bl.x - tl.x, bl.y - tl.y)
        let rightHeight = hypot(br.x - tr.x, br.y - tr.y)
        let docWidth  = Int(ceil(max(topWidth, bottomWidth)))
        let docHeight = Int(ceil(max(leftHeight, rightHeight)))
        guard docWidth > 0, docHeight > 0 else {
            return UIImage(cgImage: cgImage)
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: docWidth, height: docHeight),
            format: format
        )
        return renderer.image { _ in }
    }
}
