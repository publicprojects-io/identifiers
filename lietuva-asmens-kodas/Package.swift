// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "lietuva-asmens-kodas-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLietuvaAsmensKodas", targets: ["PublicProjectsLietuvaAsmensKodas"]),
    ],
    targets: [
        .target(name: "PublicProjectsLietuvaAsmensKodas", path: "implementations/swift/Sources/PublicProjectsLietuvaAsmensKodas"),
        .testTarget(name: "PublicProjectsLietuvaAsmensKodasTests", dependencies: ["PublicProjectsLietuvaAsmensKodas"], path: "implementations/swift/Tests/PublicProjectsLietuvaAsmensKodasTests"),
    ]
)
