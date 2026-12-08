// swift-tools-version: 5.9

import Foundation
import PackageDescription

// Written by realm_dart/scripts/package-spm.sh
let binaryVersion = "20.2.0"
let binaryChecksum = "c5e37a35d44bbbfb524ed7941c6885034357beef55c6b2b5b953ba3e9d27d425"

// Use a locally built binary if there is one, otherwise download the released one.
// Xcode caches the result: after adding or removing it, run `swift package purge-cache`.
let localBinary = "Frameworks/realm_dart.xcframework"
let packageDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let realmDart: Target =
    FileManager.default.fileExists(atPath: packageDirectory.appendingPathComponent(localBinary).path)
    ? .binaryTarget(name: "realm_dart", path: localBinary)
    : .binaryTarget(
        name: "realm_dart",
        url: "https://github.com/HereTrix/realm-dart/releases/download/\(binaryVersion)/realm_dart-macos.xcframework.zip",
        checksum: binaryChecksum
    )

let package = Package(
    name: "realm",
    platforms: [
        .macOS("10.15")
    ],
    products: [
        .library(name: "realm", targets: ["realm"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "realm",
            dependencies: [
                "realm_native",
                "realm_dart",
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .target(
            name: "realm_native",
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("z"),
                .linkedLibrary("compression")
            ]
        ),
        realmDart
    ]
)
