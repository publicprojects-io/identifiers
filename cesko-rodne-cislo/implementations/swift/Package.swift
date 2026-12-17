// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "cesko-rodne-cislo-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsCeskoRodneCislo", targets: ["PublicProjectsCeskoRodneCislo"]),
    ],
    targets: [
        .target(name: "PublicProjectsCeskoRodneCislo"),
        .testTarget(name: "PublicProjectsCeskoRodneCisloTests", dependencies: ["PublicProjectsCeskoRodneCislo"]),
    ]
)
