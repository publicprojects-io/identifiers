// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "romania-cod-numeric-personal-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsRomaniaCodNumericPersonal", targets: ["PublicProjectsRomaniaCodNumericPersonal"]),
    ],
    targets: [
        .target(name: "PublicProjectsRomaniaCodNumericPersonal", path: "implementations/swift/Sources/PublicProjectsRomaniaCodNumericPersonal"),
        .testTarget(name: "PublicProjectsRomaniaCodNumericPersonalTests", dependencies: ["PublicProjectsRomaniaCodNumericPersonal"], path: "implementations/swift/Tests/PublicProjectsRomaniaCodNumericPersonalTests"),
    ]
)
