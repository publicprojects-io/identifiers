// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "malaysia-kad-pengenalan-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsMalaysiaKadPengenalan", targets: ["PublicProjectsMalaysiaKadPengenalan"]),
    ],
    targets: [
        .target(name: "PublicProjectsMalaysiaKadPengenalan", path: "implementations/swift/Sources/PublicProjectsMalaysiaKadPengenalan"),
        .testTarget(name: "PublicProjectsMalaysiaKadPengenalanTests", dependencies: ["PublicProjectsMalaysiaKadPengenalan"], path: "implementations/swift/Tests/PublicProjectsMalaysiaKadPengenalanTests"),
    ]
)
