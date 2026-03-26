import Foundation
import UIKit

enum TestImageLoader {
    static func loadImage(named name: String) -> UIImage? {
        // .process puts files directly in the bundle
        let nameWithoutExt = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension

        if let url = Bundle.module.url(forResource: nameWithoutExt, withExtension: ext) {
            guard let data = try? Data(contentsOf: url) else { return nil }
            return UIImage(data: data)
        }

        // Fallback: try with subdirectory (for .copy mode)
        if let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Resources") {
            guard let data = try? Data(contentsOf: url) else { return nil }
            return UIImage(data: data)
        }

        return nil
    }

    static func loadDocImage(_ number: Int) -> UIImage? {
        loadImage(named: "doc\(number).jpg")
    }

    static var allDocImages: [UIImage] {
        (1...5).compactMap { loadDocImage($0) }
    }
}
