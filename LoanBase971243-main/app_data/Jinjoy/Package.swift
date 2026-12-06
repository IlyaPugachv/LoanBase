// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "JinjoyDataLibrary",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "JinjoyDataLibrary",
            targets: ["JinjoyDataLibrary"]
        )
    ],
    targets: [
        .target(
            name: "JinjoyLibrary",
            path: "Sources/JinjoyLibrary",
            publicHeadersPath: "include"
        ),
        .target(
            name: "JinjoyDataLibrary",
            dependencies: ["JinjoyLibrary"],
            path: "Sources/JinjoyDataLibrary"
        )
    ]
)
