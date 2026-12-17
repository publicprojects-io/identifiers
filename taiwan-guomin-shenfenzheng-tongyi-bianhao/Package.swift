// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "taiwan-guomin-shenfenzheng-tongyi-bianhao-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao", targets: ["PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao"]),
    ],
    targets: [
        .target(name: "PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao", path: "implementations/swift/Sources/PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao"),
        .testTarget(name: "PublicProjectsTaiwanGuominShenfenzhengTongyiBianhaoTests", dependencies: ["PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao"], path: "implementations/swift/Tests/PublicProjectsTaiwanGuominShenfenzhengTongyiBianhaoTests"),
    ]
)
