// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "swift_garuda",
    platforms: [.macOS("26.4")],
    dependencies: [
        .package(url: "https://github.com/grepjava/garuda", from: "2.2.0")
    ],
    targets: [
        .executableTarget(
            name: "swift_garuda",
            dependencies: [
                .product(name: "Garuda", package: "garuda"),
                .product(name: "GarudaSQLite", package: "garuda"),
            ]
        )
    ]
)
