// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "romania-pasaport-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsRomaniaPasaport", targets: ["PublicProjectsRomaniaPasaport"]),
    ],
    targets: [
        .target(name: "PublicProjectsRomaniaPasaport", path: "implementations/swift/Sources/PublicProjectsRomaniaPasaport"),
        .testTarget(name: "PublicProjectsRomaniaPasaportTests", dependencies: ["PublicProjectsRomaniaPasaport"], path: "implementations/swift/Tests/PublicProjectsRomaniaPasaportTests"),
    ]
)
