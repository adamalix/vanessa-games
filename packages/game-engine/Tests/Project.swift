import ProjectDescription

let project = Project(
    name: "GameEngineTests",
    targets: [
        .target(
            name: "SharedGameEngineTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.adamalix.vanessagames.sharedgameenginetests",
            deploymentTargets: .iOS("26.0"),
            infoPlist: .default,
            sources: ["SharedGameEngineTests/**/*.swift"],
            dependencies: [
                .external(name: "SharedGameEngine")
            ]
        )
    ],
    schemes: [
        .scheme(
            name: "SharedGameEngine",
            shared: true,
            buildAction: .buildAction(targets: ["SharedGameEngineTests"]),
            testAction: .targets(["SharedGameEngineTests"])
        )
    ]
)
