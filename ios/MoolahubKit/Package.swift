// swift-tools-version: 6.0

import PackageDescription

// Moolahub's Swift code that is not user interface lives here, so it can be built and tested
// without the app. The app target is added once the bundle identifier is set.
//
// Skeleton only: no product code before Gate A passes (docs/plan/execution-plan.md).
let package = Package(
    name: "MoolahubKit",
    platforms: [
        .iOS(.v17),
        // macOS is listed only so `swift test` runs on a Mac without a simulator.
        .macOS(.v14),
    ],
    products: [
        .library(name: "MoolahubCore", targets: ["MoolahubCore"])
    ],
    targets: [
        .target(name: "MoolahubCore"),
        .testTarget(name: "MoolahubCoreTests", dependencies: ["MoolahubCore"]),
    ],
    // Swift 6 mode makes data-race safety a compile error, not a warning.
    swiftLanguageModes: [.v6]
)
