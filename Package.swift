// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "MortonCodeMetal",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "MortonCodeMetal",
            targets: ["MortonCodeMetal"]
        ),
        .executable(
            name: "MortonBenchmarks",
            targets: ["MortonBenchmarks"]
        )
    ],
    targets: [
        .target(
            name: "MortonCodeMetal",
            path: "MortonCodeMetal",
            resources: [
                .process("Shaders")
            ]
        ),
        .executableTarget(
            name: "MortonBenchmarks",
            dependencies: ["MortonCodeMetal"],
            path: "Benchmarks/MortonBenchmarks"
        ),
        .testTarget(
            name: "MortonCodeMetalTests",
            dependencies: ["MortonCodeMetal"]
        )
    ]
)
