// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "osterreich-sozialversicherungsnummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsOsterreichSozialversicherungsnummer", targets: ["PublicProjectsOsterreichSozialversicherungsnummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsOsterreichSozialversicherungsnummer", path: "implementations/swift/Sources/PublicProjectsOsterreichSozialversicherungsnummer"),
        .testTarget(name: "PublicProjectsOsterreichSozialversicherungsnummerTests", dependencies: ["PublicProjectsOsterreichSozialversicherungsnummer"], path: "implementations/swift/Tests/PublicProjectsOsterreichSozialversicherungsnummerTests"),
    ]
)
