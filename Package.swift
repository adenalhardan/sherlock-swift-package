// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Sherlock",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Sherlock",
            targets: ["Sherlock"]
        )
    ],
    targets: [
        .target(
            name: "Sherlock"
        )
    ],
    swiftLanguageModes: [.v6]
)
