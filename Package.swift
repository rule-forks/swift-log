// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-log",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Logging", targets: ["Logging"]),
        .library(name: "InMemoryLogging", targets: ["InMemoryLogging"]),
    ],
    traits: [
        .trait(name: "MaxLogLevelDebug", description: "Debug and above available (compiles out trace)"),
        .trait(name: "MaxLogLevelInfo", description: "Info and above available (compiles out trace, debug)"),
        .trait(name: "MaxLogLevelNotice", description: "Notice and above available (compiles out trace, debug, info)"),
        .trait(
            name: "MaxLogLevelWarning",
            description: "Warning and above available (compiles out trace, debug, info, notice)"
        ),
        .trait(
            name: "MaxLogLevelError",
            description: "Error and above available (compiles out trace, debug, info, notice, warning)"
        ),
        .trait(name: "MaxLogLevelCritical", description: "Only critical available (compiles out all except critical)"),
        .trait(name: "MaxLogLevelNone", description: "All logging compiled out (no log levels available)"),
        .default(enabledTraits: []),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/log", branch: "main"),
    ],
    targets: [
        .target(
            name: "Logging",
            dependencies: [
                .product(name: "Lock", package: "lock"),
                .product(name: "Log", package: "log"),
            ]
        ),
        .target(
            name: "InMemoryLogging",
            dependencies: [
                .target(name: "Logging"),
                .product(name: "Lock", package: "lock"),
                .product(name: "Log", package: "log"),
            ]
        ),
        .testTarget(
            name: "LoggingTests",
            dependencies: [
                .target(name: "Logging")
            ]
        ),
        .testTarget(
            name: "InMemoryLoggingTests",
            dependencies: [
                .target(name: "InMemoryLogging"),
                .target(name: "Logging"),
            ]
        ),
        .testTarget(
            name: "Logging Fork Tests",
            dependencies: [
                .target(name: "InMemoryLogging"),
                .target(name: "Logging"),
            ],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}
