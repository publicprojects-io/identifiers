// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ellada-dematerialised-securities-system-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsElladaDematerialisedSecuritiesSystem", targets: ["PublicProjectsElladaDematerialisedSecuritiesSystem"]),
    ],
    targets: [
        .target(name: "PublicProjectsElladaDematerialisedSecuritiesSystem", path: "implementations/swift/Sources/PublicProjectsElladaDematerialisedSecuritiesSystem"),
        .testTarget(name: "PublicProjectsElladaDematerialisedSecuritiesSystemTests", dependencies: ["PublicProjectsElladaDematerialisedSecuritiesSystem"], path: "implementations/swift/Tests/PublicProjectsElladaDematerialisedSecuritiesSystemTests"),
    ]
)
