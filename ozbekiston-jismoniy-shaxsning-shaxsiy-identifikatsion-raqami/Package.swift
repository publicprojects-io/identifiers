// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami", targets: ["PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami"]),
    ],
    targets: [
        .target(name: "PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami", path: "implementations/swift/Sources/PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami"),
        .testTarget(name: "PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiTests", dependencies: ["PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami"], path: "implementations/swift/Tests/PublicProjectsOzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiTests"),
    ]
)
