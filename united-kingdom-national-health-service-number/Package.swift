// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "united-kingdom-national-health-service-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsUnitedKingdomNationalHealthServiceNumber", targets: ["PublicProjectsUnitedKingdomNationalHealthServiceNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsUnitedKingdomNationalHealthServiceNumber", path: "implementations/swift/Sources/PublicProjectsUnitedKingdomNationalHealthServiceNumber"),
        .testTarget(name: "PublicProjectsUnitedKingdomNationalHealthServiceNumberTests", dependencies: ["PublicProjectsUnitedKingdomNationalHealthServiceNumber"], path: "implementations/swift/Tests/PublicProjectsUnitedKingdomNationalHealthServiceNumberTests"),
    ]
)
