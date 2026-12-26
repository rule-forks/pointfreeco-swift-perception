// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "pointfreeco-swift-perception",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "PerceptionCore", targets: ["PerceptionCore"]),
        .library(name: "Perception", targets: ["Perception"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-issue-reporting", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-macro-testing", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "Perception",
            dependencies: [
                .target(name: "PerceptionCore"),
                .target(name: "PerceptionMacros"),
            ]
        ),
        .target(
            name: "PerceptionCore",
            dependencies: [
                // Only the check for untracked access reports issues, and it stands behind SwiftUI.
                .product(
                    name: "IssueReporting",
                    package: "pointfreeco-swift-issue-reporting",
                    condition: .when(platforms: [.macOS, .macCatalyst, .iOS, .tvOS, .watchOS, .visionOS])
                ),
                .product(name: "Lock", package: "lock"),
            ]
        ),
        .macro(
            name: "PerceptionMacros",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "PerceptionTests",
            dependencies: [
                .target(name: "Perception")
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "PerceptionMacrosTests",
            dependencies: [
                .target(name: "PerceptionMacros"),
                .product(name: "MacroTesting", package: "pointfreeco-swift-macro-testing"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "Perception Fork Tests",
            dependencies: [
                .target(name: "Perception")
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
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}

// Point-Free marks its own names as deprecated from the first system that has Observation, and this package builds for
// later systems only. So each use of a name inside the package warns, and the warning stays one.
for target in package.targets where ["Perception", "PerceptionCore"].contains(target.name) {
    target.swiftSettings = (target.swiftSettings ?? []) + [.treatWarning("DeprecatedDeclaration", as: .warning)]
}
