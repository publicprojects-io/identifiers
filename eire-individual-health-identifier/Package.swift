// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "eire-individual-health-identifier-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEireIndividualHealthIdentifier", targets: ["PublicProjectsEireIndividualHealthIdentifier"]),
    ],
    targets: [
        .target(name: "PublicProjectsEireIndividualHealthIdentifier", path: "implementations/swift/Sources/PublicProjectsEireIndividualHealthIdentifier"),
        .testTarget(name: "PublicProjectsEireIndividualHealthIdentifierTests", dependencies: ["PublicProjectsEireIndividualHealthIdentifier"], path: "implementations/swift/Tests/PublicProjectsEireIndividualHealthIdentifierTests"),
    ]
)
