// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "uganda-national-identification-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsUgandaNationalIdentificationNumber", targets: ["PublicProjectsUgandaNationalIdentificationNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsUgandaNationalIdentificationNumber"),
        .testTarget(name: "PublicProjectsUgandaNationalIdentificationNumberTests", dependencies: ["PublicProjectsUgandaNationalIdentificationNumber"]),
    ]
)
