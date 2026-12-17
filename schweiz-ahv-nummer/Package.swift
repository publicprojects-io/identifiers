// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "schweiz-ahv-nummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSchweizAhvNummer", targets: ["PublicProjectsSchweizAhvNummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsSchweizAhvNummer", path: "implementations/swift/Sources/PublicProjectsSchweizAhvNummer"),
        .testTarget(name: "PublicProjectsSchweizAhvNummerTests", dependencies: ["PublicProjectsSchweizAhvNummer"], path: "implementations/swift/Tests/PublicProjectsSchweizAhvNummerTests"),
    ]
)
