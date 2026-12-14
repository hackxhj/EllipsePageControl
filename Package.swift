// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "EllipsePageControl",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "EllipsePageControl", targets: ["EllipsePageControl"])
    ],
    targets: [
        .target(
            name: "EllipsePageControl",
            path: "Sources/EllipsePageControl"
        ),
        .testTarget(
            name: "EllipsePageControlTests",
            dependencies: ["EllipsePageControl"],
            path: "Tests/EllipsePageControlTests"
        )
    ]
)
