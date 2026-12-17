// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "peru-documento-nacional-de-identidad-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPeruDocumentoNacionalDeIdentidad", targets: ["PublicProjectsPeruDocumentoNacionalDeIdentidad"]),
    ],
    targets: [
        .target(name: "PublicProjectsPeruDocumentoNacionalDeIdentidad", path: "implementations/swift/Sources/PublicProjectsPeruDocumentoNacionalDeIdentidad"),
        .testTarget(name: "PublicProjectsPeruDocumentoNacionalDeIdentidadTests", dependencies: ["PublicProjectsPeruDocumentoNacionalDeIdentidad"], path: "implementations/swift/Tests/PublicProjectsPeruDocumentoNacionalDeIdentidadTests"),
    ]
)
