// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "australia-individual-healthcare-identifier-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsAustraliaIndividualHealthcareIdentifier", targets: ["PublicProjectsAustraliaIndividualHealthcareIdentifier"]),
    ],
    targets: [
        .target(name: "PublicProjectsAustraliaIndividualHealthcareIdentifier", path: "implementations/swift/Sources/PublicProjectsAustraliaIndividualHealthcareIdentifier"),
        .testTarget(name: "PublicProjectsAustraliaIndividualHealthcareIdentifierTests", dependencies: ["PublicProjectsAustraliaIndividualHealthcareIdentifier"], path: "implementations/swift/Tests/PublicProjectsAustraliaIndividualHealthcareIdentifierTests"),
    ]
)
