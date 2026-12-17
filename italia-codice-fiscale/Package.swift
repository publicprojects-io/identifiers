// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "italia-codice-fiscale-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsItaliaCodiceFiscale", targets: ["PublicProjectsItaliaCodiceFiscale"]),
    ],
    targets: [
        .target(name: "PublicProjectsItaliaCodiceFiscale", path: "implementations/swift/Sources/PublicProjectsItaliaCodiceFiscale"),
        .testTarget(name: "PublicProjectsItaliaCodiceFiscaleTests", dependencies: ["PublicProjectsItaliaCodiceFiscale"], path: "implementations/swift/Tests/PublicProjectsItaliaCodiceFiscaleTests"),
    ]
)
