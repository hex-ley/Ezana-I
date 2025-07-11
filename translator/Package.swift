// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "Ezana-I",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.2.0"),
    ],
    targets: [
        .executableTarget(
            name: "ezana",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
            swiftSettings: [ .swiftLanguageMode(.v5) ]
        ),
        .testTarget(
            name: "ezanaTests",
            dependencies:  ["ezana"],
            // resources:     [ .process("VMCode") ],
            swiftSettings: [ .swiftLanguageMode(.v5) ]
        )
    ]
)
