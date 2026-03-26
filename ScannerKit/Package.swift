// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ScannerKit",
    platforms: [.iOS(.v18)],
    products: [
        .library(
            name: "ScannerKit",
            targets: ["ScannerKit"]),
    ],
    targets: [
        .target(
            name: "ScannerKit",
            dependencies: ["ImageScannerKit"],
//            linkerSettings: [
//                .linkedFramework("opencv2")
//            ]
        ),
        .testTarget(
            name: "ScannerKitTests",
            dependencies: ["ScannerKit", "opencv2"],
            resources: [.process("Resources")]
        ),
        .binaryTarget(name: "ImageScannerKit",
                      path: "../xcframeworks/ImageScannerKit.xcframework"),
        .binaryTarget(name: "opencv2",
                      path: "../opencv2.xcframework")
    ]
)
