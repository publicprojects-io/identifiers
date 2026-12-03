// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "singapore-national-registration-identity-card-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSingaporeNationalRegistrationIdentityCard", targets: ["PublicProjectsSingaporeNationalRegistrationIdentityCard"]),
    ],
    targets: [
        .target(name: "PublicProjectsSingaporeNationalRegistrationIdentityCard"),
        .testTarget(name: "PublicProjectsSingaporeNationalRegistrationIdentityCardTests", dependencies: ["PublicProjectsSingaporeNationalRegistrationIdentityCard"]),
    ]
)
