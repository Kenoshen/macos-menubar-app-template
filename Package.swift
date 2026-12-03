// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MenuBarApp",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.6.0"),
    ],
    targets: [
        // Pure logic with no AppKit, so it can be unit tested.
        .target(name: "MenuBarAppCore"),
        // The app: menu bar item, windows, system integration.
        .executableTarget(
            name: "MenuBarApp",
            dependencies: [
                "MenuBarAppCore",
                .product(name: "Sparkle", package: "Sparkle"),
            ]
        ),
        .testTarget(
            name: "MenuBarAppCoreTests",
            dependencies: ["MenuBarAppCore"]
        ),
    ]
)
