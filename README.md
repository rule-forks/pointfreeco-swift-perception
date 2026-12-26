# pointfreeco-swift-perception

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `pointfreeco/swift-perception`. Not affiliated with `pointfreeco`.

The API of Point-Free's [swift-perception](https://github.com/pointfreeco/swift-perception) 2.0.12, over the Observation module of the Swift toolchain and rule.codes' [lock](https://github.com/rule-codes/lock).

Point-Free's library brings Swift's Observation to systems older than iOS 17 and macOS 14. This package builds for version 27 of Apple's systems only, where Observation is always there. So the copy of Observation that Point-Free's library carries for older systems is gone, and the names stay. Use this package when your code, or a library you take, is written against Point-Free's names. New code uses `@Observable`.

Code that is written against Point-Free's library builds against this one when its manifest changes the lines below. The modules are still `Perception` and `PerceptionCore`.

| Point-Free's name | What gives it here |
|---|---|
| `PerceptionRegistrar` | The toolchain's `ObservationRegistrar`, which the struct wraps |
| `withPerceptionTracking` | The toolchain's `withObservationTracking` |
| `Perceptions` | The toolchain's `Observations`, which the struct wraps |
| `Perceptible` | Point-Free's protocol. The macro makes each such type `Observable` too, as the original does |
| The macros `@Perceptible`, `@PerceptionTracked` and `@PerceptionIgnored` | Point-Free's code, over [swift-syntax](https://github.com/swiftlang/swift-syntax) |
| `WithPerceptionTracking` | A view, scene or other content that passes its content on, as the original does on systems that have Observation |
| `Environment.init(_:)` and `View.environment(_:)` for a perceptible object | Point-Free's code |
| `PerceptionTracking` and the overloads of `withPerceptionTracking` behind the SPI `SwiftUI` | Declarations that track nothing. The original's track nothing either where the toolchain has Observation |
| `Perception.Bindable` | The declaration. As in the original, the compiler refuses it from iOS 17 and macOS 14 on and names SwiftUI's `@Bindable` |
| The warning that a view reads perceptible state without tracking it, in debug builds | Point-Free's code, with rule.codes' lock and `reportIssue` of the fork [pointfreeco-swift-issue-reporting](https://github.com/rule-forks/pointfreeco-swift-issue-reporting) |

```swift
// Point-Free's package
.package(url: "https://github.com/pointfreeco/swift-perception", from: "2.0.12")
.product(name: "Perception", package: "swift-perception")

// This fork
.package(url: "https://github.com/rule-forks/pointfreeco-swift-perception", branch: "main")
.product(name: "Perception", package: "pointfreeco-swift-perception")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

With that version the compiler takes the overloads for `Observable` types, in the original too. SwiftUI then tracks each `@Perceptible` model by itself, and the warning about untracked state no longer appears for it.

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/pointfreeco/swift-perception`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/pointfreeco/swift-perception --mirror https://github.com/rule-forks/pointfreeco-swift-perception
swift package config set-mirror --original https://github.com/pointfreeco/swift-perception.git --mirror https://github.com/rule-forks/pointfreeco-swift-perception
```

The same holds for `https://github.com/pointfreeco/swift-issue-reporting`: this package stands on its fork, so a dependency that takes the original needs the mirror to `https://github.com/rule-forks/pointfreeco-swift-issue-reporting` too.

A scratch package on Linux with Swift 6.4.4 proved the dependency, product and mirror lines on 25 December 2026: beside Point-Free's own swift-sharing 2.10.1, which takes both originals, it builds and prints the same as with the original.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## What is kept from swift-perception 2.0.12

These files are Point-Free's, byte for byte:

- `Sources/PerceptionMacros`: the macros give Point-Free's shape, and no rule.codes package makes a type perceptible.
- `Sources/PerceptionCore/SwiftUI/Environment.swift`: the functions that read and set a perceptible object in SwiftUI's environment are Point-Free's own names.
- `Sources/PerceptionCore/Internal/Locals.swift`: the task locals that switch the check for untracked state are Point-Free's own names.
- `Sources/PerceptionCore/Internal/Deprecations.swift`: one older form of `access`, which calls the present one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE-MIT`. The files whose header names the Swift project are Apple's and the Swift project authors', under the Apache License 2.0 with Runtime Library Exception in `LICENSE-APACHE`. Each file that comes from the upstream keeps its header.
