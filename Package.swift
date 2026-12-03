// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-3986",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "RFC 3986",
            targets: ["RFC 3986"]
        ),
        .library(
            name: "RFC 3986 Standard Library Integration",
            targets: ["RFC 3986 Standard Library Integration"]
        ),
        .library(
            name: "RFC 3986 Foundation Integration",
            targets: ["RFC 3986 Foundation Integration"]
        ),
    ],
    traits: [
        .trait(name: "Coder", description: "Host text serialization")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main",
            traits: [
                .trait(name: "Parser", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/serializer",
            branch: "main",
            traits: [
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-4291",
            branch: "main",
            traits: ["Coder"]
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-791",
            branch: "main",
            traits: ["Coder"]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4007", branch: "main"),
        .package(url: "https://github.com/rule-codes/span", branch: "main", traits: ["Iterator"]),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Bit", "Ordinal", "Difference"]),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: [
                .trait(name: "LEB128", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/coder",
            branch: "main",
            traits: [
                .trait(name: "Checkpoint", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Always", condition: .when(traits: ["Coder"])),
                .trait(name: "Append", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "FlatMap", condition: .when(traits: ["Coder"])),
                .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-5952",
            branch: "main",
            traits: ["Coder"]
        ),
    ],
    targets: [
        .target(
            name: "RFC 3986",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "RFC 791", package: "ietf-rfc-791"),
                .product(name: "RFC 4007", package: "ietf-rfc-4007"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Either", package: "either"),
                .product(name: "Parser", package: "parser"),
                .product(name: "RFC 5952", package: "ietf-rfc-5952"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .target(
            name: "RFC 3986 Standard Library Integration",
            dependencies: [
                .target(name: "RFC 3986")
            ]
        ),
        .target(
            name: "RFC 3986 Foundation Integration",
            dependencies: [
                .target(name: "RFC 3986"),
                .product(name: "ASCII", package: "ascii"),
            ]
        ),
        .testTarget(
            name: "RFC 3986 Foundation Integration Tests",
            dependencies: [
                .target(name: "RFC 3986"),
                .target(name: "RFC 3986 Foundation Integration"),
            ]
        ),
        .testTarget(
            name: "RFC 3986 Standard Library Integration Tests",
            dependencies: [
                .target(name: "RFC 3986"),
                .target(name: "RFC 3986 Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "RFC 3986 Tests",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .target(name: "RFC 3986"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "RFC 4007", package: "ietf-rfc-4007"),
                .product(name: "RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "RFC 5952", package: "ietf-rfc-5952"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Binary", package: "binary"),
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
