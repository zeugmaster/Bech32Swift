// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Bech32Swift",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .watchOS(.v6),
        .tvOS(.v13)
    ],
    products: [
        .library(
            name: "Bech32Swift",
            targets: ["Bech32Swift"])
    ],
    targets: [
        .target(
            name: "Bech32Swift",
            dependencies: []),
        .testTarget(
            name: "Bech32SwiftTests",
            dependencies: ["Bech32Swift"])
    ]
)

