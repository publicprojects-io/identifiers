// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "liechtenstein-national-identity-card-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLiechtensteinNationalIdentityCardNumber", targets: ["PublicProjectsLiechtensteinNationalIdentityCardNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsLiechtensteinNationalIdentityCardNumber", path: "implementations/swift/Sources/PublicProjectsLiechtensteinNationalIdentityCardNumber"),
        .testTarget(name: "PublicProjectsLiechtensteinNationalIdentityCardNumberTests", dependencies: ["PublicProjectsLiechtensteinNationalIdentityCardNumber"], path: "implementations/swift/Tests/PublicProjectsLiechtensteinNationalIdentityCardNumberTests"),
    ]
)
