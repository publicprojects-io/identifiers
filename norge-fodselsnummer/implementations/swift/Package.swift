// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "norge-fodselsnummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsNorgeFodselsnummer", targets: ["PublicProjectsNorgeFodselsnummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsNorgeFodselsnummer"),
        .testTarget(name: "PublicProjectsNorgeFodselsnummerTests", dependencies: ["PublicProjectsNorgeFodselsnummer"]),
    ]
)
