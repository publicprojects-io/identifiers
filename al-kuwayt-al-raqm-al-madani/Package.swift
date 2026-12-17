// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "al-kuwayt-al-raqm-al-madani-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsAlKuwaytAlRaqmAlMadani", targets: ["PublicProjectsAlKuwaytAlRaqmAlMadani"]),
    ],
    targets: [
        .target(name: "PublicProjectsAlKuwaytAlRaqmAlMadani", path: "implementations/swift/Sources/PublicProjectsAlKuwaytAlRaqmAlMadani"),
        .testTarget(name: "PublicProjectsAlKuwaytAlRaqmAlMadaniTests", dependencies: ["PublicProjectsAlKuwaytAlRaqmAlMadani"], path: "implementations/swift/Tests/PublicProjectsAlKuwaytAlRaqmAlMadaniTests"),
    ]
)
