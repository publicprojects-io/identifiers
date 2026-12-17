// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresi", targets: ["PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresi"]),
    ],
    targets: [
        .target(name: "PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresi", path: "implementations/swift/Sources/PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresi"),
        .testTarget(name: "PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresiTests", dependencies: ["PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresi"], path: "implementations/swift/Tests/PublicProjectsAzerbaycanVergiOdeyicisininEynilesdirmeNomresiTests"),
    ]
)
