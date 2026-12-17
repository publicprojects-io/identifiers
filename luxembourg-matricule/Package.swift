// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "luxembourg-matricule-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLuxembourgMatricule", targets: ["PublicProjectsLuxembourgMatricule"]),
    ],
    targets: [
        .target(name: "PublicProjectsLuxembourgMatricule", path: "implementations/swift/Sources/PublicProjectsLuxembourgMatricule"),
        .testTarget(name: "PublicProjectsLuxembourgMatriculeTests", dependencies: ["PublicProjectsLuxembourgMatricule"], path: "implementations/swift/Tests/PublicProjectsLuxembourgMatriculeTests"),
    ]
)
