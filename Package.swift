// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "queue",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(name: "Queue Primitive", targets: ["Queue Primitive"]),

        .library(name: "Queue Small Primitive", targets: ["Queue Small Primitive"]),

        .library(name: "Queue", targets: ["Queue"]),

        .library(name: "Queue Linked", targets: ["Queue Linked"]),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "Queue Linked: linked queues, over Buffer Linked")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Ring", "Linked", "Shared"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/span",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/affine",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [

        .target(
            name: "Queue Primitive",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Protocol", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Affine", package: "affine"),
            ]
        ),

        .target(
            name: "Queue Small Primitive",
            dependencies: [
                .target(name: "Queue Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
            ]
        ),

        .target(
            name: "Queue",
            dependencies: [
                .target(name: "Queue Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Protocol", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Span", package: "span"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Affine", package: "affine"),
            ]
        ),

        .testTarget(
            name: "Queue Tests",
            dependencies: [
                .target(name: "Queue"),
                .target(name: "Queue Small Primitive"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Memory Small", package: "memory"),
            ]
        ),
        .target(
            name: "Queue Linked",
            dependencies: [
                .target(name: "Queue Primitive"),
                .target(name: "Queue"),
                .product(name: "Buffer Linked", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),

                .product(name: "Buffer Ring", package: "buffer"),
            ],
            path: "Sources/Queue Linked"
        ),
        .testTarget(
            name: "Queue Linked Tests",
            dependencies: [
                .target(name: "Queue Linked"),
                .product(name: "Index", package: "index"),

                .product(name: "Buffer Ring", package: "buffer"),
            ],
            path: "Tests/Queue Linked Tests"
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
