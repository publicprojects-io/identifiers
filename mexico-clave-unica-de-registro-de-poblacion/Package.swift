// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "mexico-clave-unica-de-registro-de-poblacion-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion", targets: ["PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion"]),
    ],
    targets: [
        .target(name: "PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion", path: "implementations/swift/Sources/PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion"),
        .testTarget(name: "PublicProjectsMexicoClaveUnicaDeRegistroDePoblacionTests", dependencies: ["PublicProjectsMexicoClaveUnicaDeRegistroDePoblacion"], path: "implementations/swift/Tests/PublicProjectsMexicoClaveUnicaDeRegistroDePoblacionTests"),
    ]
)
