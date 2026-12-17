// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "senegal-carte-d-identite-biometrique-cedeao-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao", targets: ["PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao"]),
    ],
    targets: [
        .target(name: "PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao", path: "implementations/swift/Sources/PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao"),
        .testTarget(name: "PublicProjectsSenegalCarteDIdentiteBiometriqueCedeaoTests", dependencies: ["PublicProjectsSenegalCarteDIdentiteBiometriqueCedeao"], path: "implementations/swift/Tests/PublicProjectsSenegalCarteDIdentiteBiometriqueCedeaoTests"),
    ]
)
