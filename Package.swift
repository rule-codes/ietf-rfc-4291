// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-4291",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 4291",
            targets: ["IETF RFC 4291"]
        )
    ],
    traits: [
        .trait(name: "Coder", description: "Wire coders for RFC 4291 types")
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
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: [
                .trait(name: "LEB128", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
                .trait(name: "Parser", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Append", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Product", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 4291",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "ASCII", package: "ascii"),
                .product(
                    name: "ASCII Grammar",
                    package: "ascii",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Byte", package: "byte"),
                .product(
                    name: "Binary Parser",
                    package: "binary",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(
                    name: "Serializer",
                    package: "serializer",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 4291 Tests",
            dependencies: [
                .target(name: "IETF RFC 4291"),
                .product(name: "Byte", package: "byte"),
                .product(name: "ASCII", package: "ascii"),
                .product(
                    name: "ASCII Grammar",
                    package: "ascii",
                    condition: .when(traits: ["Coder"])
                ),
                .product(
                    name: "Binary Parser",
                    package: "binary",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(
                    name: "Serializer",
                    package: "serializer",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Binary", package: "binary", condition: .when(traits: ["Coder"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
