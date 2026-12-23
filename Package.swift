// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MViewer",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "MViewer",
            path: "Sources/MViewer",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        // Logic only (no windows): run with `swift test`. Not part of the app build.
        .testTarget(
            name: "MViewerTests",
            dependencies: ["MViewer"],
            path: "Tests/MViewerTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
