// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "alba-community-health-index-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsAlbaCommunityHealthIndex", targets: ["PublicProjectsAlbaCommunityHealthIndex"]),
    ],
    targets: [
        .target(name: "PublicProjectsAlbaCommunityHealthIndex"),
        .testTarget(name: "PublicProjectsAlbaCommunityHealthIndexTests", dependencies: ["PublicProjectsAlbaCommunityHealthIndex"]),
    ]
)
