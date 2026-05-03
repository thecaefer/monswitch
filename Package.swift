// swift-tools-version:5.4
import PackageDescription

let package = Package(
    name: "monswitch",
    platforms: [
        .macOS(.v11)
    ],
    targets: [
        .executableTarget(
            name: "monswitch",
            path: "Sources/monswitch"
        )
    ]
)
