// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LogLensKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "LogLensKit", targets: ["LogLensKit"])
    ],
    targets: [
        .target(name: "LogLensKit"),
        .testTarget(name: "LogLensKitTests", dependencies: ["LogLensKit"])
    ]
)
