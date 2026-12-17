// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ecuador-cedula-de-identidad-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEcuadorCedulaDeIdentidad", targets: ["PublicProjectsEcuadorCedulaDeIdentidad"]),
    ],
    targets: [
        .target(name: "PublicProjectsEcuadorCedulaDeIdentidad", path: "implementations/swift/Sources/PublicProjectsEcuadorCedulaDeIdentidad"),
        .testTarget(name: "PublicProjectsEcuadorCedulaDeIdentidadTests", dependencies: ["PublicProjectsEcuadorCedulaDeIdentidad"], path: "implementations/swift/Tests/PublicProjectsEcuadorCedulaDeIdentidadTests"),
    ]
)
