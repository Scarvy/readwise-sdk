// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "readwise-swift",
  platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
  products: [.library(name: "Readwise", targets: ["Readwise"])],
  targets: [
    .target(name: "Readwise"),
    .testTarget(
      name: "ReadwiseTests",
      dependencies: ["Readwise"],
      resources: [.copy("openapi.json")]
    ),
  ]
)
