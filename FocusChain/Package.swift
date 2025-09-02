// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "FocusChain",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "FocusChain",
            targets: ["FocusChain"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "FocusChain",
            dependencies: []),
        .testTarget(
            name: "FocusChainTests",
            dependencies: ["FocusChain"]),
    ]
)