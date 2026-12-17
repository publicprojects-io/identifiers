// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "belgique-numero-de-registre-national-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsBelgiqueNumeroDeRegistreNational", targets: ["PublicProjectsBelgiqueNumeroDeRegistreNational"]),
    ],
    targets: [
        .target(name: "PublicProjectsBelgiqueNumeroDeRegistreNational", path: "implementations/swift/Sources/PublicProjectsBelgiqueNumeroDeRegistreNational"),
        .testTarget(name: "PublicProjectsBelgiqueNumeroDeRegistreNationalTests", dependencies: ["PublicProjectsBelgiqueNumeroDeRegistreNational"], path: "implementations/swift/Tests/PublicProjectsBelgiqueNumeroDeRegistreNationalTests"),
    ]
)
