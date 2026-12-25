// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//
//
// Changed for this fork: the toolchain's Observation does the work.

import Observation

@available(iOS, deprecated: 17, renamed: "withObservationTracking")
@available(macOS, deprecated: 14, renamed: "withObservationTracking")
@available(watchOS, deprecated: 10, renamed: "withObservationTracking")
@available(tvOS, deprecated: 17, renamed: "withObservationTracking")
public func withPerceptionTracking<T>(
    _ apply: () -> T,
    onChange: @autoclosure () -> @Sendable () -> Void
) -> T {
    #if DEBUG && canImport(SwiftUI)
        let apply = { _PerceptionLocals.$isInPerceptionTracking.withValue(true, operation: apply) }
    #endif
    return withObservationTracking(apply, onChange: onChange())
}

@_spi(SwiftUI)
public struct PerceptionTracking: Sendable {
    @_spi(SwiftUI)
    public init(_ list: _AccessList?) {}
}

extension PerceptionTracking {

    public var changed: AnyKeyPath? { nil }

    @_spi(SwiftUI)
    public static func _installTracking(
        _ tracking: PerceptionTracking,
        willSet: (@Sendable (PerceptionTracking) -> Void)? = nil,
        didSet: (@Sendable (PerceptionTracking) -> Void)? = nil
    ) {}

    @_spi(SwiftUI)
    public static func _installTracking(_ list: _AccessList, onChange: @escaping @Sendable () -> Void) {}

    public func cancel() {}
}

@_spi(SwiftUI)
public func withPerceptionTracking<T>(
    _ apply: () -> T,
    willSet: @escaping @Sendable (PerceptionTracking) -> Void,
    didSet: @escaping @Sendable (PerceptionTracking) -> Void
) -> T {
    apply()
}

@_spi(SwiftUI)
public func withPerceptionTracking<T>(
    _ apply: () -> T,
    willSet: @escaping @Sendable (PerceptionTracking) -> Void
) -> T {
    apply()
}

@_spi(SwiftUI)
public func withPerceptionTracking<T>(
    _ apply: () -> T,
    didSet: @escaping @Sendable (PerceptionTracking) -> Void
) -> T {
    apply()
}
