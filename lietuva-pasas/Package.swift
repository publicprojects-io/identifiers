// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "lietuva-pasas-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLietuvaPasas", targets: ["PublicProjectsLietuvaPasas"]),
    ],
    targets: [
        .target(name: "PublicProjectsLietuvaPasas", path: "implementations/swift/Sources/PublicProjectsLietuvaPasas"),
        .testTarget(name: "PublicProjectsLietuvaPasasTests", dependencies: ["PublicProjectsLietuvaPasas"], path: "implementations/swift/Tests/PublicProjectsLietuvaPasasTests"),
    ]
)
