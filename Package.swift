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

        .library(name: "Queue", targets: ["Queue"]),

        .library(name: "Queue Small", targets: ["Queue Small"]),

        .library(name: "Queue Linked", targets: ["Queue Linked"]),

        .library(name: "Queue Test Support", targets: ["Queue Test Support"]),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "Queue Linked: linked queues, over Buffer Linked")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Ring", "Linked", "Sharing"]),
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
        .package(url: "https://github.com/rule-codes/bit", branch: "main", traits: ["Vector"]),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [

        .target(
            name: "Queue Small",
            dependencies: [
                .target(name: "Queue"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Small", package: "memory"),
            ]
        ),

        .target(
            name: "Queue",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Affine", package: "affine"),
            ]
        ),

        .target(
            name: "Queue Test Support",
            dependencies: [
                .target(name: "Queue"),
                .product(name: "Buffer Test Support", package: "buffer"),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Queue Tests",
            dependencies: [
                .target(name: "Queue"),
                .target(name: "Queue Test Support"),
                .target(name: "Queue Small"),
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
                .product(name: "Bit Vector", package: "bit"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Storage", package: "storage"),
            ]
        ),
        .target(
            name: "Queue Linked",
            dependencies: [
                .target(name: "Queue"),
                .product(name: "Buffer Linked", package: "buffer", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["BufferLinked"])),

                .product(name: "Buffer Ring", package: "buffer", condition: .when(traits: ["BufferLinked"])),
            ],
            path: "Sources/Queue Linked"
        ),
        .testTarget(
            name: "Queue Linked Tests",
            dependencies: [
                .target(name: "Queue Linked"),
                .product(name: "Index", package: "index"),

                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Random", package: "random", condition: .when(traits: ["BufferLinked"])),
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
