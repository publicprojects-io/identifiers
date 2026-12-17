// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "france-numero-d-identification-au-repertoire-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsFranceNumeroDIdentificationAuRepertoire", targets: ["PublicProjectsFranceNumeroDIdentificationAuRepertoire"]),
    ],
    targets: [
        .target(name: "PublicProjectsFranceNumeroDIdentificationAuRepertoire"),
        .testTarget(name: "PublicProjectsFranceNumeroDIdentificationAuRepertoireTests", dependencies: ["PublicProjectsFranceNumeroDIdentificationAuRepertoire"]),
    ]
)
