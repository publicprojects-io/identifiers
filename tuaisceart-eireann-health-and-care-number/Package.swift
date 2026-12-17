// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "tuaisceart-eireann-health-and-care-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsTuaisceartEireannHealthAndCareNumber", targets: ["PublicProjectsTuaisceartEireannHealthAndCareNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsTuaisceartEireannHealthAndCareNumber", path: "implementations/swift/Sources/PublicProjectsTuaisceartEireannHealthAndCareNumber"),
        .testTarget(name: "PublicProjectsTuaisceartEireannHealthAndCareNumberTests", dependencies: ["PublicProjectsTuaisceartEireannHealthAndCareNumber"], path: "implementations/swift/Tests/PublicProjectsTuaisceartEireannHealthAndCareNumberTests"),
    ]
)
