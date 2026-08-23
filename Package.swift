// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScarcityClock",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "ScarcityClock", targets: ["ScarcityClock"])],
    targets: [.executableTarget(name: "ScarcityClock")]
)
