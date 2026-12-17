// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "qazaqstan-zheke-saikestendiru-nomiri-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsQazaqstanZhekeSaikestendiruNomiri", targets: ["PublicProjectsQazaqstanZhekeSaikestendiruNomiri"]),
    ],
    targets: [
        .target(name: "PublicProjectsQazaqstanZhekeSaikestendiruNomiri", path: "implementations/swift/Sources/PublicProjectsQazaqstanZhekeSaikestendiruNomiri"),
        .testTarget(name: "PublicProjectsQazaqstanZhekeSaikestendiruNomiriTests", dependencies: ["PublicProjectsQazaqstanZhekeSaikestendiruNomiri"], path: "implementations/swift/Tests/PublicProjectsQazaqstanZhekeSaikestendiruNomiriTests"),
    ]
)
