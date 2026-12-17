// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "polska-numer-identyfikacji-podatkowej-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPolskaNumerIdentyfikacjiPodatkowej", targets: ["PublicProjectsPolskaNumerIdentyfikacjiPodatkowej"]),
    ],
    targets: [
        .target(name: "PublicProjectsPolskaNumerIdentyfikacjiPodatkowej", path: "implementations/swift/Sources/PublicProjectsPolskaNumerIdentyfikacjiPodatkowej"),
        .testTarget(name: "PublicProjectsPolskaNumerIdentyfikacjiPodatkowejTests", dependencies: ["PublicProjectsPolskaNumerIdentyfikacjiPodatkowej"], path: "implementations/swift/Tests/PublicProjectsPolskaNumerIdentyfikacjiPodatkowejTests"),
    ]
)
