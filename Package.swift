// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GitHubCompanion",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "GitHubCompanion", targets: ["GitHubCompanion"])
    ],
    targets: [
        .executableTarget(
            name: "GitHubCompanion"
        ),
        .testTarget(
            name: "GitHubCompanionTests",
            dependencies: ["GitHubCompanion"]
        )
    ]
)
