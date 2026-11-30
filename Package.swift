// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "REAAccountManager",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "REA", targets: ["REA"])],
    targets: [
        .target(name: "REACore"),
        .executableTarget(name: "REA", dependencies: ["REACore"]),
        .testTarget(name: "REACoreTests", dependencies: ["REACore"]),
        .testTarget(name: "REAAppTests", dependencies: ["REA", "REACore"])
    ]
)
