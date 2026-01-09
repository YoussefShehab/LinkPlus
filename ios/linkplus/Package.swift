// swift-tools-version:5.3

import PackageDescription

let package = Package(
    name: "linkplus",
    platforms: [
        .iOS(.v11)
    ],
    products: [
        .library(
            name: "linkplus",
            targets: ["linkplus"]
        )
    ],
    targets: [
        .target(
            name: "linkplus",
            path: ".",
            sources: ["Classes"]
        ),
        .testTarget(
            name: "linkplusTests",
            dependencies: ["linkplus"],
            path: "Tests"
        )
    ]
)
