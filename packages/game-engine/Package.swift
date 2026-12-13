// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SharedGameEngine",
    platforms: [.iOS("26.0")],
    products: [.library(name: "SharedGameEngine", targets: ["SharedGameEngine"])],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-dependencies", from: "1.17.2")
    ],
    targets: [
        .target(
            name: "SharedGameEngine",
            dependencies: [.product(name: "Dependencies", package: "swift-dependencies")]
        ),
        .testTarget(name: "SharedGameEngineTests", dependencies: ["SharedGameEngine"])
    ]
)
