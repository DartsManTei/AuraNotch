// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AuraNotch",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "AuraNotchCore", targets: ["AuraNotchCore"]),
        .executable(name: "AuraNotch", targets: ["AuraNotchApp"])
    ],
    targets: [
        .target(
            name: "AuraNotchCore",
            path: "Sources/AuraNotchCore"
        ),
        .executableTarget(
            name: "AuraNotchApp",
            dependencies: ["AuraNotchCore"],
            path: "Sources/AuraNotchApp"
        ),
        .testTarget(
            name: "AuraNotchCoreTests",
            dependencies: ["AuraNotchCore"],
            path: "Tests/AuraNotchCoreTests"
        )
    ]
)
