// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "libya-al-raqm-al-watani-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsLibyaAlRaqmAlWatani", targets: ["PublicProjectsLibyaAlRaqmAlWatani"]),
    ],
    targets: [
        .target(name: "PublicProjectsLibyaAlRaqmAlWatani", path: "implementations/swift/Sources/PublicProjectsLibyaAlRaqmAlWatani"),
        .testTarget(name: "PublicProjectsLibyaAlRaqmAlWataniTests", dependencies: ["PublicProjectsLibyaAlRaqmAlWatani"], path: "implementations/swift/Tests/PublicProjectsLibyaAlRaqmAlWataniTests"),
    ]
)
