// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "espana-tarjeta-sanitaria-individual-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsEspanaTarjetaSanitariaIndividual", targets: ["PublicProjectsEspanaTarjetaSanitariaIndividual"]),
    ],
    targets: [
        .target(name: "PublicProjectsEspanaTarjetaSanitariaIndividual", path: "implementations/swift/Sources/PublicProjectsEspanaTarjetaSanitariaIndividual"),
        .testTarget(name: "PublicProjectsEspanaTarjetaSanitariaIndividualTests", dependencies: ["PublicProjectsEspanaTarjetaSanitariaIndividual"], path: "implementations/swift/Tests/PublicProjectsEspanaTarjetaSanitariaIndividualTests"),
    ]
)
