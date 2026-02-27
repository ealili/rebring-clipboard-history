// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ReBring",
    platforms: [
        .macOS(.v14)
    ],
    dependencies: [
        .package(url: "https://github.com/soffes/HotKey.git", from: "0.2.0")
    ],
    targets: [
        .executableTarget(
            name: "ReBring",
            dependencies: ["HotKey"],
            path: "Sources/ReBring"
        )
    ]
)
