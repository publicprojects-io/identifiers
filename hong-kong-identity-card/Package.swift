// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "hong-kong-identity-card-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsHongKongIdentityCard", targets: ["PublicProjectsHongKongIdentityCard"]),
    ],
    targets: [
        .target(name: "PublicProjectsHongKongIdentityCard", path: "implementations/swift/Sources/PublicProjectsHongKongIdentityCard"),
        .testTarget(name: "PublicProjectsHongKongIdentityCardTests", dependencies: ["PublicProjectsHongKongIdentityCard"], path: "implementations/swift/Tests/PublicProjectsHongKongIdentityCardTests"),
    ]
)
