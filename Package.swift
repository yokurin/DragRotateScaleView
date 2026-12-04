// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "DragRotateScaleView",
    platforms: [.iOS("8.0")],
    products: [
        .library(name: "DragRotateScaleView", targets: ["DragRotateScaleView"])
    ],
    targets: [
        .target(
            name: "DragRotateScaleView",
            path: "DragRotateScaleView/Classes"
        ),
        .testTarget(
            name: "DragRotateScaleViewTests",
            dependencies: ["DragRotateScaleView"],
            path: "Example/Tests",
            exclude: ["Info.plist"]
        )
    ],
    swiftLanguageVersions: [.v5]
)
