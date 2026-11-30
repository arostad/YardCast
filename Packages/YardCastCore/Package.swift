// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "YardCastCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "YardCastCore", targets: ["YardCastCore"]),
    ],
    targets: [
        .target(
            name: "YardCastCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "YardCastCoreTests",
            dependencies: ["YardCastCore"],
            resources: [.process("Fixtures")]
        ),
    ]
)