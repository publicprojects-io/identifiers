// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomer", targets: ["PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomer"]),
    ],
    targets: [
        .target(name: "PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomer"),
        .testTarget(name: "PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomerTests", dependencies: ["PublicProjectsKyrgyzstanZhekeIdentifikatsiyalykNomer"]),
    ]
)
