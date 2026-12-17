// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "nederland-paspoort-nummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsNederlandPaspoortNummer", targets: ["PublicProjectsNederlandPaspoortNummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsNederlandPaspoortNummer", path: "implementations/swift/Sources/PublicProjectsNederlandPaspoortNummer"),
        .testTarget(name: "PublicProjectsNederlandPaspoortNummerTests", dependencies: ["PublicProjectsNederlandPaspoortNummer"], path: "implementations/swift/Tests/PublicProjectsNederlandPaspoortNummerTests"),
    ]
)
