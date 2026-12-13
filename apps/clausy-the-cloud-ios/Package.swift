// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ClausyGame",
    platforms: [.iOS("27.0")],
    products: [.library(name: "ClausyGame", targets: ["ClausyGame"])],
    dependencies: [.package(path: "../../packages/game-engine")],
    targets: [
        .target(
            name: "ClausyGame",
            dependencies: [.product(name: "SharedGameEngine", package: "game-engine")]
        )
    ]
)
