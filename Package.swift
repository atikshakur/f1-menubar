// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "F1MenuBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "F1MenuBar", targets: ["F1MenuBar"])
    ],
    targets: [
        .executableTarget(
            name: "F1MenuBar",
            path: "Sources"
        ),
        .testTarget(
            name: "F1MenuBarTests",
            dependencies: ["F1MenuBar"],
            path: "Tests/F1MenuBarTests"
        )
    ]
)
