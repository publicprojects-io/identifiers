// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "indonesia-nomor-induk-kependudukan-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsIndonesiaNomorIndukKependudukan", targets: ["PublicProjectsIndonesiaNomorIndukKependudukan"]),
    ],
    targets: [
        .target(name: "PublicProjectsIndonesiaNomorIndukKependudukan", path: "implementations/swift/Sources/PublicProjectsIndonesiaNomorIndukKependudukan"),
        .testTarget(name: "PublicProjectsIndonesiaNomorIndukKependudukanTests", dependencies: ["PublicProjectsIndonesiaNomorIndukKependudukan"], path: "implementations/swift/Tests/PublicProjectsIndonesiaNomorIndukKependudukanTests"),
    ]
)
