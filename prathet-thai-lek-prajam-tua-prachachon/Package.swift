// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "prathet-thai-lek-prajam-tua-prachachon-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPrathetThaiLekPrajamTuaPrachachon", targets: ["PublicProjectsPrathetThaiLekPrajamTuaPrachachon"]),
    ],
    targets: [
        .target(name: "PublicProjectsPrathetThaiLekPrajamTuaPrachachon", path: "implementations/swift/Sources/PublicProjectsPrathetThaiLekPrajamTuaPrachachon"),
        .testTarget(name: "PublicProjectsPrathetThaiLekPrajamTuaPrachachonTests", dependencies: ["PublicProjectsPrathetThaiLekPrajamTuaPrachachon"], path: "implementations/swift/Tests/PublicProjectsPrathetThaiLekPrajamTuaPrachachonTests"),
    ]
)
