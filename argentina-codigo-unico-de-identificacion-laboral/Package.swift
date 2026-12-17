// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "argentina-codigo-unico-de-identificacion-laboral-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral", targets: ["PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral"]),
    ],
    targets: [
        .target(name: "PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral", path: "implementations/swift/Sources/PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral"),
        .testTarget(name: "PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboralTests", dependencies: ["PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboral"], path: "implementations/swift/Tests/PublicProjectsArgentinaCodigoUnicoDeIdentificacionLaboralTests"),
    ]
)
