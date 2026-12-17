// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "turkiye-tc-kimlik-numarasi-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsTurkiyeTcKimlikNumarasi", targets: ["PublicProjectsTurkiyeTcKimlikNumarasi"]),
    ],
    targets: [
        .target(name: "PublicProjectsTurkiyeTcKimlikNumarasi", path: "implementations/swift/Sources/PublicProjectsTurkiyeTcKimlikNumarasi"),
        .testTarget(name: "PublicProjectsTurkiyeTcKimlikNumarasiTests", dependencies: ["PublicProjectsTurkiyeTcKimlikNumarasi"], path: "implementations/swift/Tests/PublicProjectsTurkiyeTcKimlikNumarasiTests"),
    ]
)
