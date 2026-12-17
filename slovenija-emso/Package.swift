// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "slovenija-emso-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSlovenijaEmso", targets: ["PublicProjectsSlovenijaEmso"]),
    ],
    targets: [
        .target(name: "PublicProjectsSlovenijaEmso", path: "implementations/swift/Sources/PublicProjectsSlovenijaEmso"),
        .testTarget(name: "PublicProjectsSlovenijaEmsoTests", dependencies: ["PublicProjectsSlovenijaEmso"], path: "implementations/swift/Tests/PublicProjectsSlovenijaEmsoTests"),
    ]
)
