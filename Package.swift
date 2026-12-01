// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "io-kernel",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IO Kernel",
            targets: ["IO Kernel"]
        ),
        .library(
            name: "IO Kernel Events",
            targets: ["IO Kernel Events"]
        ),
        .library(
            name: "IO Kernel Completions",
            targets: ["IO Kernel Completions"]
        ),
        .library(
            name: "IO Kernel Test Support",
            targets: ["IO Kernel Test Support"]
        ),
        .library(
            name: "IO Kernel Completions Test Support",
            targets: ["IO Kernel Completions Test Support"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/async-channel", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/kernel",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/async",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/executors",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/threads",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/synchronizers",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/io",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/heap",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/dictionary",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/witness",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/witnesses",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/span", branch: "main", traits: ["Byte"]),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: ["Tagged"]),
    ],
    targets: [

        .target(
            name: "IO Kernel Events",
            dependencies: [
                .product(name: "Kernel", package: "kernel"),
                .product(name: "IO", package: "io"),
                .product(name: "Executors", package: "executors"),
                .product(name: "Async Lifecycle", package: "async"),
                .product(name: "Async Channel", package: "async-channel"),
                .product(name: "Heap Primitive", package: "heap"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Dictionary", package: "dictionary"),
                .product(name: "Witness", package: "witness"),
                .product(name: "Witnesses", package: "witnesses"),
                .product(name: "Either", package: "either"),
            ],
        ),

        .target(
            name: "IO Kernel Completions",
            dependencies: [
                .product(
                    name: "Kernel",
                    package: "kernel"
                ),
                .product(
                    name: "Kernel Completion",
                    package: "kernel"
                ),
                .product(
                    name: "IO",
                    package: "io"
                ),
                .product(
                    name: "Executors",
                    package: "executors"
                ),
                .product(
                    name: "Memory",
                    package: "memory"
                ),
                .product(
                    name: "Dictionary",
                    package: "dictionary"
                ),
                .product(
                    name: "Hash Indexed Primitive",
                    package: "hash-table"
                ),
                .product(
                    name: "Buffer",
                    package: "buffer"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Synchronizer Blocking", package: "synchronizers"),
            ]
        ),

        .target(
            name: "IO Kernel",
            dependencies: [
                .target(name: "IO Kernel Events"),
                .target(name: "IO Kernel Completions"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "IO", package: "io"),
                .product(name: "Either", package: "either"),
            ]
        ),

        .target(
            name: "IO Kernel Test Support",
            dependencies: [
                .target(name: "IO Kernel"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Kernel Test Support", package: "kernel"),
                .product(name: "IO", package: "io"),
                .product(name: "Thread Actor", package: "threads"),
                .product(name: "Executors", package: "executors"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Span", package: "span"),
                .target(name: "IO Kernel Completions"),
                .target(name: "IO Kernel Events"),
                .product(name: "Kernel Completion", package: "kernel"),
            ],
            path: "Tests/Support"
        ),

        .target(
            name: "IO Kernel Completions Test Support",
            dependencies: [
                .target(name: "IO Kernel Completions"),
                .target(name: "IO Kernel Events"),
                .target(name: "IO Kernel Test Support"),
                .product(name: "Synchronizer Blocking", package: "synchronizers"),
                .product(name: "Kernel Completion", package: "kernel"),
            ],
            path: "Tests/Completions Support"
        ),

        .testTarget(
            name: "IO Kernel Blocking Tests",
            dependencies: [
                .target(name: "IO Kernel Test Support"),
                .product(name: "Span", package: "span"),
                .product(name: "Executors", package: "executors"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Memory", package: "memory"),
            ],
            path: "Tests/IO Kernel Blocking Tests"
        ),
        .testTarget(
            name: "IO Kernel Completions Tests",
            dependencies: [
                .target(name: "IO Kernel Completions"),
                .target(name: "IO Kernel Completions Test Support"),
                .product(name: "Span", package: "span"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Kernel Completion", package: "kernel"),
                .product(name: "Memory", package: "memory"),
            ]
        ),
        .testTarget(
            name: "IO Kernel Tests",
            dependencies: [
                .target(name: "IO Kernel"),
                .target(name: "IO Kernel Test Support"),
                .product(name: "Span", package: "span"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Memory", package: "memory"),
            ]
        ),
        .testTarget(
            name: "IO Kernel Events Tests",
            dependencies: [
                .product(name: "Async Channel", package: "async-channel"),
                .target(name: "IO Kernel Events"),
                .target(name: "IO Kernel Test Support"),
                .product(name: "Span", package: "span"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Memory", package: "memory"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
