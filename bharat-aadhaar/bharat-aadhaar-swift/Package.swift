// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "bharat-aadhaar-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsBharatAadhaar", targets: ["PublicProjectsBharatAadhaar"]),
    ],
    targets: [
        .target(name: "PublicProjectsBharatAadhaar"),
        .testTarget(name: "PublicProjectsBharatAadhaarTests", dependencies: ["PublicProjectsBharatAadhaar"]),
    ]
)
