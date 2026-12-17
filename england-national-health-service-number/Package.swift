// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "england-national-health-service-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEnglandNationalHealthServiceNumber", targets: ["PublicProjectsEnglandNationalHealthServiceNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsEnglandNationalHealthServiceNumber", path: "implementations/swift/Sources/PublicProjectsEnglandNationalHealthServiceNumber"),
        .testTarget(name: "PublicProjectsEnglandNationalHealthServiceNumberTests", dependencies: ["PublicProjectsEnglandNationalHealthServiceNumber"], path: "implementations/swift/Tests/PublicProjectsEnglandNationalHealthServiceNumberTests"),
    ]
)
