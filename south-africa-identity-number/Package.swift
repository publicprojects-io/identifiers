// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "south-africa-identity-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSouthAfricaIdentityNumber", targets: ["PublicProjectsSouthAfricaIdentityNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsSouthAfricaIdentityNumber", path: "implementations/swift/Sources/PublicProjectsSouthAfricaIdentityNumber"),
        .testTarget(name: "PublicProjectsSouthAfricaIdentityNumberTests", dependencies: ["PublicProjectsSouthAfricaIdentityNumber"], path: "implementations/swift/Tests/PublicProjectsSouthAfricaIdentityNumberTests"),
    ]
)
