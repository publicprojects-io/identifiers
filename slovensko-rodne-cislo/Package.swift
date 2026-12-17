// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "slovensko-rodne-cislo-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSlovenskoRodneCislo", targets: ["PublicProjectsSlovenskoRodneCislo"]),
    ],
    targets: [
        .target(name: "PublicProjectsSlovenskoRodneCislo", path: "implementations/swift/Sources/PublicProjectsSlovenskoRodneCislo"),
        .testTarget(name: "PublicProjectsSlovenskoRodneCisloTests", dependencies: ["PublicProjectsSlovenskoRodneCislo"], path: "implementations/swift/Tests/PublicProjectsSlovenskoRodneCisloTests"),
    ]
)
