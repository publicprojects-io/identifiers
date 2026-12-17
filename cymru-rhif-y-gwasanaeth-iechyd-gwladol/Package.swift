// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsCymruRhifYGwasanaethIechydGwladol", targets: ["PublicProjectsCymruRhifYGwasanaethIechydGwladol"]),
    ],
    targets: [
        .target(name: "PublicProjectsCymruRhifYGwasanaethIechydGwladol", path: "implementations/swift/Sources/PublicProjectsCymruRhifYGwasanaethIechydGwladol"),
        .testTarget(name: "PublicProjectsCymruRhifYGwasanaethIechydGwladolTests", dependencies: ["PublicProjectsCymruRhifYGwasanaethIechydGwladol"], path: "implementations/swift/Tests/PublicProjectsCymruRhifYGwasanaethIechydGwladolTests"),
    ]
)
