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

        .library(name: "Queue Test Support", targets: ["Queue Test Support"]),
        .library(name: "Queue Linked Primitive", targets: ["Queue Linked Primitive"]),
        .library(name: "Queue Linked", targets: ["Queue Linked"]),
        .library(name: "Queue Linked Test Support", targets: ["Queue Linked Test Support"]),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "Queue Linked: linked queues, over Buffer Linked"),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-ring",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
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
        .package(url: "https://github.com/rule-codes/buffer-linked", branch: "main"),
    ],
    targets: [

        .target(
            name: "Queue Primitive",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(
                    name: "Buffer Ring Bounded Primitive",
                    package: "buffer-ring"
                ),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(
                    name: "Affine",
                    package: "affine"
                ),
            ]
        ),

        .target(
            name: "Queue Small Primitive",
            dependencies: [
                .target(name: "Queue Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Small", package: "memory-allocation"),
            ]
        ),

        .target(
            name: "Queue",
            dependencies: [
                .target(name: "Queue Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(
                    name: "Buffer Ring Bounded Primitive",
                    package: "buffer-ring"
                ),
                .product(name: "Buffer Ring", package: "buffer-ring"),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Span", package: "span"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(
                    name: "Affine",
                    package: "affine"
                ),
            ]
        ),

        .target(
            name: "Queue Test Support",
            dependencies: [
                .target(name: "Queue"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Queue Tests",
            dependencies: [
                .target(name: "Queue"),
                .target(name: "Queue Small Primitive"),
                .target(name: "Queue Test Support"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Memory Small", package: "memory-allocation"),
            ]
        ),
        .target(
            name: "Queue Linked Primitive",
            dependencies: [
                .target(name: "Queue Primitive"),
                .target(name: "Queue"),
                .product(name: "Buffer Linked Primitive", package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
            ],
            path: "Sources/Queue Linked Primitive"
        ),
        .target(
            name: "Queue Linked",
            dependencies: [
                .target(name: "Queue Linked Primitive"),
                .target(name: "Queue"),
                .product(name: "Buffer Linked Primitive", package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index", package: "index"),

                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
            ],
            path: "Sources/Queue Linked"
        ),
        .target(
            name: "Queue Linked Test Support",
            dependencies: [
                .target(name: "Queue Linked"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Queue Linked Test Support"
        ),
        .testTarget(
            name: "Queue Linked Tests",
            dependencies: [
                .target(name: "Queue Linked"),
                .target(name: "Queue Linked Test Support"),

                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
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
