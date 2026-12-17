// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "united-kingdom-national-insurance-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsUnitedKingdomNationalInsuranceNumber", targets: ["PublicProjectsUnitedKingdomNationalInsuranceNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsUnitedKingdomNationalInsuranceNumber", path: "implementations/swift/Sources/PublicProjectsUnitedKingdomNationalInsuranceNumber"),
        .testTarget(name: "PublicProjectsUnitedKingdomNationalInsuranceNumberTests", dependencies: ["PublicProjectsUnitedKingdomNationalInsuranceNumber"], path: "implementations/swift/Tests/PublicProjectsUnitedKingdomNationalInsuranceNumberTests"),
    ]
)
