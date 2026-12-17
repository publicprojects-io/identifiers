// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "pakistan-computerized-national-identity-card-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPakistanComputerizedNationalIdentityCard", targets: ["PublicProjectsPakistanComputerizedNationalIdentityCard"]),
    ],
    targets: [
        .target(name: "PublicProjectsPakistanComputerizedNationalIdentityCard", path: "implementations/swift/Sources/PublicProjectsPakistanComputerizedNationalIdentityCard"),
        .testTarget(name: "PublicProjectsPakistanComputerizedNationalIdentityCardTests", dependencies: ["PublicProjectsPakistanComputerizedNationalIdentityCard"], path: "implementations/swift/Tests/PublicProjectsPakistanComputerizedNationalIdentityCardTests"),
    ]
)
