// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "espana-codigo-de-identificacion-fiscal-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEspanaCodigoDeIdentificacionFiscal", targets: ["PublicProjectsEspanaCodigoDeIdentificacionFiscal"]),
    ],
    targets: [
        .target(name: "PublicProjectsEspanaCodigoDeIdentificacionFiscal", path: "implementations/swift/Sources/PublicProjectsEspanaCodigoDeIdentificacionFiscal"),
        .testTarget(name: "PublicProjectsEspanaCodigoDeIdentificacionFiscalTests", dependencies: ["PublicProjectsEspanaCodigoDeIdentificacionFiscal"], path: "implementations/swift/Tests/PublicProjectsEspanaCodigoDeIdentificacionFiscalTests"),
    ]
)
