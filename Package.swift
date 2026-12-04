// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "polygon",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Polygon", targets: ["Polygon"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/segment", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ray", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "Polygon",
            dependencies: [
                .product(name: "Segment", package: "segment"),
                .product(name: "Point", package: "point"),
                .product(name: "Ray", package: "ray"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .testTarget(
            name: "Polygon Tests",
            dependencies: [
                .target(name: "Polygon"),
                .product(name: "Point", package: "point"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ray", package: "ray"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
