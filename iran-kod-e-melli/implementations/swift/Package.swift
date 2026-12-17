// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "iran-kod-e-melli-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsIranKodEMelli", targets: ["PublicProjectsIranKodEMelli"]),
    ],
    targets: [
        .target(name: "PublicProjectsIranKodEMelli"),
        .testTarget(name: "PublicProjectsIranKodEMelliTests", dependencies: ["PublicProjectsIranKodEMelli"]),
    ]
)
