// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "sverige-personnummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsSverigePersonnummer", targets: ["PublicProjectsSverigePersonnummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsSverigePersonnummer", path: "implementations/swift/Sources/PublicProjectsSverigePersonnummer"),
        .testTarget(name: "PublicProjectsSverigePersonnummerTests", dependencies: ["PublicProjectsSverigePersonnummer"], path: "implementations/swift/Tests/PublicProjectsSverigePersonnummerTests"),
    ]
)
