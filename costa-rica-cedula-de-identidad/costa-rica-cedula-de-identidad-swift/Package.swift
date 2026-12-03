// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "costa-rica-cedula-de-identidad-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsCostaRicaCedulaDeIdentidad", targets: ["PublicProjectsCostaRicaCedulaDeIdentidad"]),
    ],
    targets: [
        .target(name: "PublicProjectsCostaRicaCedulaDeIdentidad"),
        .testTarget(name: "PublicProjectsCostaRicaCedulaDeIdentidadTests", dependencies: ["PublicProjectsCostaRicaCedulaDeIdentidad"]),
    ]
)
