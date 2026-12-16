// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager needs this file at the top of the repository.

let package = Package(
  name: "readwise-sdk",
  platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
  products: [.library(name: "Readwise", targets: ["Readwise"])],
  targets: [
    .target(name: "Readwise", path: "packages/swift/Sources/Readwise"),
    .testTarget(
      name: "ReadwiseTests",
      dependencies: ["Readwise"],
      path: "packages/swift/Tests/ReadwiseTests",
      resources: [.copy("openapi.json")]
    ),
  ]
)
