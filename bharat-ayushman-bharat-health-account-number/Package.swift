// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "bharat-ayushman-bharat-health-account-number-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsBharatAyushmanBharatHealthAccountNumber", targets: ["PublicProjectsBharatAyushmanBharatHealthAccountNumber"]),
    ],
    targets: [
        .target(name: "PublicProjectsBharatAyushmanBharatHealthAccountNumber", path: "implementations/swift/Sources/PublicProjectsBharatAyushmanBharatHealthAccountNumber"),
        .testTarget(name: "PublicProjectsBharatAyushmanBharatHealthAccountNumberTests", dependencies: ["PublicProjectsBharatAyushmanBharatHealthAccountNumber"], path: "implementations/swift/Tests/PublicProjectsBharatAyushmanBharatHealthAccountNumberTests"),
    ]
)
