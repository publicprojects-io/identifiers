// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "magyarorszag-taj-szam-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsMagyarorszagTajSzam", targets: ["PublicProjectsMagyarorszagTajSzam"]),
    ],
    targets: [
        .target(name: "PublicProjectsMagyarorszagTajSzam", path: "implementations/swift/Sources/PublicProjectsMagyarorszagTajSzam"),
        .testTarget(name: "PublicProjectsMagyarorszagTajSzamTests", dependencies: ["PublicProjectsMagyarorszagTajSzam"], path: "implementations/swift/Tests/PublicProjectsMagyarorszagTajSzamTests"),
    ]
)
