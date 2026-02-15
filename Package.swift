// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Volmouse",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "Volmouse",
            targets: ["Volmouse"]
        )
    ],
    targets: [
        .executableTarget(
            name: "Volmouse",
            dependencies: [],
            path: "Volmouse",
            exclude: ["Info.plist"],
            sources: [
                "VolmouseApp.swift",
                "AppCoordinator.swift",
                "Controllers/VolumeController.swift",
                "Controllers/EventMonitor.swift",
                "Controllers/PreferencesManager.swift",
                "UI/MenuBarUI.swift",
                "Models/VolumeState.swift",
                "Models/AppPreferences.swift",
                "Models/PermissionState.swift"
            ],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        ),
        .testTarget(
            name: "VolmouseTests",
            dependencies: ["Volmouse"],
            path: "VolmouseTests"
        )
    ]
)
