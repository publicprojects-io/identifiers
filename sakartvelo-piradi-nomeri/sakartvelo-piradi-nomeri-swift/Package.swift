// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "sakartvelo-piradi-nomeri-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSakartveloPiradiNomeri", targets: ["PublicProjectsSakartveloPiradiNomeri"]),
    ],
    targets: [
        .target(name: "PublicProjectsSakartveloPiradiNomeri"),
        .testTarget(name: "PublicProjectsSakartveloPiradiNomeriTests", dependencies: ["PublicProjectsSakartveloPiradiNomeri"]),
    ]
)
