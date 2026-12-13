// swift-tools-version: 6.2
import PackageDescription

#if TUIST
import struct ProjectDescription.PackageSettings

// The app and its hosted tests must use the same copy of the game modules.
let packageSettings = PackageSettings(
    productTypes: [
        "ClausyGame": .framework,
        "SharedGameEngine": .framework,
        "Clocks": .framework,
        "CombineSchedulers": .framework,
        "ConcurrencyExtras": .framework,
        "Dependencies": .framework,
        "IssueReporting": .framework,
        "IssueReportingTestSupport": .framework
    ]
)
#endif

let package = Package(
    name: "VanessaGames",
    dependencies: [
        .package(path: "../apps/clausy-the-cloud-ios"),
        .package(path: "../packages/game-engine"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7")
    ]
)
