// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "nederland-burgerservice-nummer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsNederlandBurgerserviceNummer", targets: ["PublicProjectsNederlandBurgerserviceNummer"]),
    ],
    targets: [
        .target(name: "PublicProjectsNederlandBurgerserviceNummer", path: "implementations/swift/Sources/PublicProjectsNederlandBurgerserviceNummer"),
        .testTarget(name: "PublicProjectsNederlandBurgerserviceNummerTests", dependencies: ["PublicProjectsNederlandBurgerserviceNummer"], path: "implementations/swift/Tests/PublicProjectsNederlandBurgerserviceNummerTests"),
    ]
)
