import Lock

#if DEBUG && canImport(SwiftUI)
    import Foundation
    public import IssueReporting
    import MachO
#endif

@available(
    iOS,
    deprecated: 17,
    message: "'isPerceptionCheckingEnabled' is no longer needed in iOS 17+."
)
@available(
    macOS,
    deprecated: 14,
    message: "'isPerceptionCheckingEnabled' is no longer needed in macOS 14+."
)
@available(
    watchOS,
    deprecated: 10,
    message: "'isPerceptionCheckingEnabled' is no longer needed in watchOS 10+."
)
@available(
    tvOS,
    deprecated: 17,
    message: "'isPerceptionCheckingEnabled' is no longer needed in tvOS 17+."
)
public var isPerceptionCheckingEnabled: Bool {
    get { checking.withLock { $0 } }
    set { checking.withLock { $0 = newValue } }
}

#if DEBUG && canImport(SwiftUI)
    // SAFETY: the setting is a synchronous global of the original's API, which any thread reads and writes.
    private let checking = Lock(true)
#else
    // SAFETY: the setting is a synchronous global of the original's API, which any thread reads and writes.
    private let checking = Lock(false)
#endif

#if DEBUG && canImport(SwiftUI)
    extension PerceptionRegistrar {
        @_transparent
        @usableFromInline
        func check<Subject, Member>(_ keyPath: KeyPath<Subject, Member>) {
            if _isPerceptionCheckingEnabled,
                PerceptionCore.isPerceptionCheckingEnabled,
                !_PerceptionLocals.isInPerceptionTracking,
                !_PerceptionLocals.skipPerceptionChecking,
                isSwiftUI()
            {
                reportIssue(
                    """
                    Perceptible state '\(keyPath)' was accessed from a view but is not being tracked.

                    Use this warning's stack trace to locate the view in question and wrap it with a \
                    'WithPerceptionTracking' view. For example:

                      var body: some View {
                        WithPerceptionTracking {
                          // ...
                        }
                      }

                    This must also be done for any subviews with escaping trailing closures, such as \
                    'GeometryReader':

                      GeometryReader { proxy in
                        WithPerceptionTracking {
                          // ...
                        }
                      }

                    If a view is using a binding derived from perceptible '@State', use \
                    '@Perception.Bindable', instead. For example:

                      @State var model = Model()
                      var body: some View {
                        WithPerceptionTracking {
                          @Perception.Bindable var model = model
                          Stepper("\\(count)", value: $model.count)
                        }
                      }

                    """
                )
            }
        }
    }

    // SAFETY: a synchronous read of a model, on any thread, looks its call stack up here. No actor can own it.
    private let stacks = Lock<[Int: Bool]>([:])

    @usableFromInline
    func isSwiftUI() -> Bool {
        let addresses = Thread.callStackReturnAddresses
        let location = addresses.hashValue
        return stacks.withLock { stacks in
            if let known = stacks[location] { return known }
            let result = addresses.reversed().contains { address in
                graph.contains { $0.contains(address.uintValue) }
            }
            stacks[location] = result
            return result
        }
    }

    private let graph: [Range<UInt>] = (0..<_dyld_image_count()).compactMap { image in
        guard let name = unsafe _dyld_get_image_name(image),
            unsafe String(cString: name).hasSuffix("/AttributeGraph"),
            let header = unsafe _dyld_get_image_header(image)
        else { return nil }
        var size: UInt = 0
        #if _pointerBitWidth(_64)
            let text = unsafe header.withMemoryRebound(to: mach_header_64.self, capacity: 1) { header in
                unsafe getsegmentdata(header, "__TEXT", &size)
            }
        #else
            let text = unsafe getsegmentdata(header, "__TEXT", &size)
        #endif
        guard let text = unsafe text else { return nil }
        let start = unsafe UInt(bitPattern: text)
        return start..<start + size
    }
#endif
