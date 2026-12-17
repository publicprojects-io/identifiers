// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "latvija-personas-kods-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLatvijaPersonasKods", targets: ["PublicProjectsLatvijaPersonasKods"]),
    ],
    targets: [
        .target(name: "PublicProjectsLatvijaPersonasKods", path: "implementations/swift/Sources/PublicProjectsLatvijaPersonasKods"),
        .testTarget(name: "PublicProjectsLatvijaPersonasKodsTests", dependencies: ["PublicProjectsLatvijaPersonasKods"], path: "implementations/swift/Tests/PublicProjectsLatvijaPersonasKodsTests"),
    ]
)
