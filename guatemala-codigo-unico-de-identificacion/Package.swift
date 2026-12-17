// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "guatemala-codigo-unico-de-identificacion-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsGuatemalaCodigoUnicoDeIdentificacion", targets: ["PublicProjectsGuatemalaCodigoUnicoDeIdentificacion"]),
    ],
    targets: [
        .target(name: "PublicProjectsGuatemalaCodigoUnicoDeIdentificacion", path: "implementations/swift/Sources/PublicProjectsGuatemalaCodigoUnicoDeIdentificacion"),
        .testTarget(name: "PublicProjectsGuatemalaCodigoUnicoDeIdentificacionTests", dependencies: ["PublicProjectsGuatemalaCodigoUnicoDeIdentificacion"], path: "implementations/swift/Tests/PublicProjectsGuatemalaCodigoUnicoDeIdentificacionTests"),
    ]
)
