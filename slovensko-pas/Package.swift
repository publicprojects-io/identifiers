// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "slovensko-pas-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSlovenskoPas", targets: ["PublicProjectsSlovenskoPas"]),
    ],
    targets: [
        .target(name: "PublicProjectsSlovenskoPas", path: "implementations/swift/Sources/PublicProjectsSlovenskoPas"),
        .testTarget(name: "PublicProjectsSlovenskoPasTests", dependencies: ["PublicProjectsSlovenskoPas"], path: "implementations/swift/Tests/PublicProjectsSlovenskoPasTests"),
    ]
)
