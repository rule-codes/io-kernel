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
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/kernel",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/async",
            branch: "main",
            traits: ["Deque"]
        ),
        .package(
            url: "https://github.com/rule-codes/linux",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/thread",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/synchronizer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/io",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear"]),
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
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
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
    ],
    targets: [
        .target(
            name: "IO Kernel",
            dependencies: [
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Kernel Completion", package: "kernel"),
                .product(name: "IO", package: "io"),
                .product(name: "Thread Executor", package: "thread"),
                .product(name: "Async Lifecycle", package: "async"),
                .product(name: "Async Channel", package: "async"),
                .product(name: "Heap Primitive", package: "heap"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Dictionary", package: "dictionary"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Witness", package: "witness"),
                .product(name: "Witnesses", package: "witnesses"),
                .product(name: "Either", package: "either"),
            ]
        ),
        .testTarget(
            name: "IO Kernel Tests",
            dependencies: [
                .target(name: "IO Kernel"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Kernel Completion", package: "kernel"),
                .product(name: "Kernel Test Support", package: "kernel"),
                .product(name: "IO Test Support", package: "io"),
                .product(name: "Async Channel", package: "async"),
                .product(name: "Thread Actor", package: "thread"),
                .product(name: "Thread Executor", package: "thread"),
                .product(name: "Synchronizer Blocking", package: "synchronizer"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Test Support", package: "memory"),
                .product(name: "Span", package: "span"),
                .product(name: "Span Test Support", package: "span"),
                .product(
                    name: "Linux Test Support",
                    package: "linux",
                    condition: .when(platforms: [.linux])
                ),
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
