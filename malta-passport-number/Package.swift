// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "malta-passport-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsMaltaPassportNumber", targets: ["PublicProjectsMaltaPassportNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsMaltaPassportNumber", path: "implementations/swift/Sources/PublicProjectsMaltaPassportNumber"),
        .testTarget(name: "PublicProjectsMaltaPassportNumberTests", dependencies: ["PublicProjectsMaltaPassportNumber"], path: "implementations/swift/Tests/PublicProjectsMaltaPassportNumberTests"),
    ]
)
