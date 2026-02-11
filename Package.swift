// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AstuteMemory",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "AstuteMemory",
            targets: ["AstuteMemory"]
        ),
    ],
    targets: [
        .target(
            name: "AstuteMemory"
        ),

        .testTarget(
            name: "AstuteMemoryTests",
            dependencies: ["AstuteMemory"]
        ),
    ]
)
