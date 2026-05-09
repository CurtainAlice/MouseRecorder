// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MouseRecorder",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MouseRecorder",
            path: "Sources/MouseRecorder",
            linkerSettings: [
                .linkedFramework("Cocoa"),
                .linkedFramework("Carbon"),
                .linkedFramework("CoreGraphics"),
            ]
        )
    ]
)
