import ProjectDescription

// SnapshotTesting reads its baselines beside the test source on the developer's Mac.
let localSnapshots = !Environment.isCI

let project = Project(
    name: "ClausyTheCloud",
    settings: .settings(
        base: SettingsDictionary()
            .automaticCodeSigning(devTeam: "8373S8M9H3")
            .swiftVersion("6.2")
            .merging([
                "SWIFT_STRICT_CONCURRENCY": "complete",
                "SWIFT_UPCOMING_FEATURE_CONCISE_MAGIC_FILE": "YES",
                "SWIFT_UPCOMING_FEATURE_FORWARD_TRAILING_CLOSURES": "YES",
                "SWIFT_UPCOMING_FEATURE_EXISTENTIAL_ANY": "YES",
                "SWIFT_UPCOMING_FEATURE_BARE_SLASH_REGEX_LITERALS": "YES",
                "SWIFT_UPCOMING_FEATURE_DEPRECATE_APPLICATION_MAIN": "YES",
                "SWIFT_UPCOMING_FEATURE_ISOLATED_DEFAULT_VALUES": "YES",
                "SWIFT_UPCOMING_FEATURE_GLOBAL_ACTOR_ISOLATED_TYPEALIAS": "YES",
                "SWIFT_DEFAULT_ACTOR_ISOLATION": "MainActor"
            ])
    ),
    targets: [
        .target(
            name: "ClausyTheCloud",
            destinations: .iOS,
            product: .app,
            bundleId: "com.adamalix.vanessagames.clausythecloud",
            deploymentTargets: .iOS("27.0"),
            infoPlist: .extendingDefault(
                with: [
                    "CFBundleDisplayName": "Clausy the Cloud",
                    "CADisableMinimumFrameDurationOnPhone": true,
                    "CFBundleIcons": [
                        "CFBundlePrimaryIcon": [
                            "CFBundleIconFiles": [],
                            "CFBundleIconName": "AppIcon"
                        ]
                    ],
                    "CFBundleIcons~ipad": [
                        "CFBundlePrimaryIcon": [
                            "CFBundleIconFiles": [],
                            "CFBundleIconName": "AppIcon"
                        ]
                    ],
                    "ITSAppUsesNonExemptEncryption": false,
                    "LSApplicationCategoryType": "public.app-category.kids-games",
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": ""
                    ],
                    "UISupportedInterfaceOrientations": [
                        "UIInterfaceOrientationPortrait",
                        "UIInterfaceOrientationLandscapeLeft",
                        "UIInterfaceOrientationLandscapeRight"
                    ],
                    "UISupportedInterfaceOrientations~ipad": [
                        "UIInterfaceOrientationPortrait",
                        "UIInterfaceOrientationPortraitUpsideDown",
                        "UIInterfaceOrientationLandscapeLeft",
                        "UIInterfaceOrientationLandscapeRight"
                    ]
                ]
            ),
            resources: ["../../../packages/clausy-assets/public/garden/*"],
            buildableFolders: ["Sources", "Resources"],
            dependencies: [
                .external(name: "ClausyGame")
            ]
        ),

        // MARK: - Tests
        .target(
            name: "ClausyTheCloudTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.adamalix.vanessagames.clausythecloudtests",
            deploymentTargets: .iOS("27.0"),
            infoPlist: .default,
            sources: [
                .glob(
                    "../Tests/**/*.swift",
                    excluding: localSnapshots ? [] : ["../Tests/SnapshotTests/**"]
                )
            ],
            dependencies: [
                .target(name: "ClausyTheCloud"),
                .external(name: "ClausyGame")
            ] + (localSnapshots ? [.external(name: "SnapshotTesting")] : [])
        )
    ],
    schemes: [
        .scheme(
            name: "ClausyTheCloud",
            shared: true,
            buildAction: .buildAction(targets: ["ClausyTheCloud"]),
            testAction: .targets(["ClausyTheCloudTests"]),
            runAction: .runAction(executable: "ClausyTheCloud")
        )
    ]
)
