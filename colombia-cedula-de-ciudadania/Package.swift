// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "colombia-cedula-de-ciudadania-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsColombiaCedulaDeCiudadania", targets: ["PublicProjectsColombiaCedulaDeCiudadania"]),
    ],
    targets: [
        .target(name: "PublicProjectsColombiaCedulaDeCiudadania", path: "implementations/swift/Sources/PublicProjectsColombiaCedulaDeCiudadania"),
        .testTarget(name: "PublicProjectsColombiaCedulaDeCiudadaniaTests", dependencies: ["PublicProjectsColombiaCedulaDeCiudadania"], path: "implementations/swift/Tests/PublicProjectsColombiaCedulaDeCiudadaniaTests"),
    ]
)
