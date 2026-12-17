// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "hanguk-jumin-deungnok-beonho-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsHangukJuminDeungnokBeonho", targets: ["PublicProjectsHangukJuminDeungnokBeonho"]),
    ],
    targets: [
        .target(name: "PublicProjectsHangukJuminDeungnokBeonho", path: "implementations/swift/Sources/PublicProjectsHangukJuminDeungnokBeonho"),
        .testTarget(name: "PublicProjectsHangukJuminDeungnokBeonhoTests", dependencies: ["PublicProjectsHangukJuminDeungnokBeonho"], path: "implementations/swift/Tests/PublicProjectsHangukJuminDeungnokBeonhoTests"),
    ]
)
