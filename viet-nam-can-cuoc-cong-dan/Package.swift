// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "viet-nam-can-cuoc-cong-dan-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsVietNamCanCuocCongDan", targets: ["PublicProjectsVietNamCanCuocCongDan"]),
    ],
    targets: [
        .target(name: "PublicProjectsVietNamCanCuocCongDan", path: "implementations/swift/Sources/PublicProjectsVietNamCanCuocCongDan"),
        .testTarget(name: "PublicProjectsVietNamCanCuocCongDanTests", dependencies: ["PublicProjectsVietNamCanCuocCongDan"], path: "implementations/swift/Tests/PublicProjectsVietNamCanCuocCongDanTests"),
    ]
)
