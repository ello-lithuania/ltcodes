// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "LTCodes",
    products: [
        .library(name: "LTCodes", targets: ["LTCodes"]),
    ],
    targets: [
        .target(name: "LTCodes", path: "swift/Sources/LTCodes"),
        .testTarget(name: "LTCodesTests", dependencies: ["LTCodes"], path: "swift/Tests/LTCodesTests"),
    ]
)
