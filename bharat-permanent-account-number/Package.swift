// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "bharat-permanent-account-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsBharatPermanentAccountNumber", targets: ["PublicProjectsBharatPermanentAccountNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsBharatPermanentAccountNumber", path: "implementations/swift/Sources/PublicProjectsBharatPermanentAccountNumber"),
        .testTarget(name: "PublicProjectsBharatPermanentAccountNumberTests", dependencies: ["PublicProjectsBharatPermanentAccountNumber"], path: "implementations/swift/Tests/PublicProjectsBharatPermanentAccountNumberTests"),
    ]
)
