// swift-tools-version: 6.4
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let package = Package(
    name: "swift_garuda",
    platforms: [.macOS("26.4")],
    dependencies: [
        .package(url: "https://github.com/grepjava/garuda", from: "2.2.0")
    ],
    targets: [
        .target(
            name: "SwiftGarudaCore",
            dependencies: [
                .product(name: "Garuda", package: "garuda"),
                .product(name: "GarudaSQLite", package: "garuda"),
                .product(name: "GarudaPostgres", package: "garuda"),
            ],
            swiftSettings: swiftSettings
        ),
        .executableTarget(
            name: "swift_garuda",
            dependencies: ["SwiftGarudaCore"],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "SwiftGarudaTests",
            dependencies: [
                "SwiftGarudaCore",
                .product(name: "GarudaTesting", package: "garuda"),
            ],
            swiftSettings: swiftSettings
        ),
    ]
)
