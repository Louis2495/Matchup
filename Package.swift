// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MatchupCore",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [.library(name: "MatchupCore", targets: ["MatchupCore"])],
    targets: [
        .target(name: "MatchupCore"),
        .testTarget(name: "MatchupCoreTests", dependencies: ["MatchupCore"])
    ]
)
