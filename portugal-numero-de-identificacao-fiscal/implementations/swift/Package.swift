// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "portugal-numero-de-identificacao-fiscal-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPortugalNumeroDeIdentificacaoFiscal", targets: ["PublicProjectsPortugalNumeroDeIdentificacaoFiscal"]),
    ],
    targets: [
        .target(name: "PublicProjectsPortugalNumeroDeIdentificacaoFiscal"),
        .testTarget(name: "PublicProjectsPortugalNumeroDeIdentificacaoFiscalTests", dependencies: ["PublicProjectsPortugalNumeroDeIdentificacaoFiscal"]),
    ]
)
