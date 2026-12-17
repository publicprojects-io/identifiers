// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "yisrael-teudat-zehut-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsYisraelTeudatZehut", targets: ["PublicProjectsYisraelTeudatZehut"]),
    ],
    targets: [
        .target(name: "PublicProjectsYisraelTeudatZehut", path: "implementations/swift/Sources/PublicProjectsYisraelTeudatZehut"),
        .testTarget(name: "PublicProjectsYisraelTeudatZehutTests", dependencies: ["PublicProjectsYisraelTeudatZehut"], path: "implementations/swift/Tests/PublicProjectsYisraelTeudatZehutTests"),
    ]
)
