// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "mongol-registriin-dugaar-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsMongolRegistriinDugaar", targets: ["PublicProjectsMongolRegistriinDugaar"]),
    ],
    targets: [
        .target(name: "PublicProjectsMongolRegistriinDugaar", path: "implementations/swift/Sources/PublicProjectsMongolRegistriinDugaar"),
        .testTarget(name: "PublicProjectsMongolRegistriinDugaarTests", dependencies: ["PublicProjectsMongolRegistriinDugaar"], path: "implementations/swift/Tests/PublicProjectsMongolRegistriinDugaarTests"),
    ]
)
