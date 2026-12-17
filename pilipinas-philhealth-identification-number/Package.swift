// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "pilipinas-philhealth-identification-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsPilipinasPhilhealthIdentificationNumber", targets: ["PublicProjectsPilipinasPhilhealthIdentificationNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsPilipinasPhilhealthIdentificationNumber", path: "implementations/swift/Sources/PublicProjectsPilipinasPhilhealthIdentificationNumber"),
        .testTarget(name: "PublicProjectsPilipinasPhilhealthIdentificationNumberTests", dependencies: ["PublicProjectsPilipinasPhilhealthIdentificationNumber"], path: "implementations/swift/Tests/PublicProjectsPilipinasPhilhealthIdentificationNumberTests"),
    ]
)
