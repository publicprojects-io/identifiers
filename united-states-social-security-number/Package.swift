// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "united-states-social-security-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsUnitedStatesSocialSecurityNumber", targets: ["PublicProjectsUnitedStatesSocialSecurityNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsUnitedStatesSocialSecurityNumber", path: "implementations/swift/Sources/PublicProjectsUnitedStatesSocialSecurityNumber"),
        .testTarget(name: "PublicProjectsUnitedStatesSocialSecurityNumberTests", dependencies: ["PublicProjectsUnitedStatesSocialSecurityNumber"], path: "implementations/swift/Tests/PublicProjectsUnitedStatesSocialSecurityNumberTests"),
    ]
)
