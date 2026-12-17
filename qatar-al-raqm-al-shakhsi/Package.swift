// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "qatar-al-raqm-al-shakhsi-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsQatarAlRaqmAlShakhsi", targets: ["PublicProjectsQatarAlRaqmAlShakhsi"]),
    ],
    targets: [
        .target(name: "PublicProjectsQatarAlRaqmAlShakhsi", path: "implementations/swift/Sources/PublicProjectsQatarAlRaqmAlShakhsi"),
        .testTarget(name: "PublicProjectsQatarAlRaqmAlShakhsiTests", dependencies: ["PublicProjectsQatarAlRaqmAlShakhsi"], path: "implementations/swift/Tests/PublicProjectsQatarAlRaqmAlShakhsiTests"),
    ]
)
