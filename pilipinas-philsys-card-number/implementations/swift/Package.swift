// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "pilipinas-philsys-card-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPilipinasPhilsysCardNumber", targets: ["PublicProjectsPilipinasPhilsysCardNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsPilipinasPhilsysCardNumber"),
        .testTarget(name: "PublicProjectsPilipinasPhilsysCardNumberTests", dependencies: ["PublicProjectsPilipinasPhilsysCardNumber"]),
    ]
)
