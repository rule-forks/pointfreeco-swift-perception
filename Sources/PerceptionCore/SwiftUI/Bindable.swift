#if canImport(Combine) && canImport(SwiftUI)
    public import SwiftUI

    @available(
        iOS,
        introduced: 13,
        obsoleted: 17,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        macOS,
        introduced: 10.15,
        obsoleted: 14,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        tvOS,
        introduced: 13,
        obsoleted: 17,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        watchOS,
        introduced: 6,
        obsoleted: 10,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(visionOS, unavailable)
    @dynamicMemberLookup
    @propertyWrapper
    public struct Bindable<Value> {
        public var wrappedValue: Value

        public var projectedValue: Bindable<Value> {
            self
        }

        public init(wrappedValue: Value) where Value: AnyObject & Perceptible {
            self.wrappedValue = wrappedValue
        }

        public init(_ wrappedValue: Value) where Value: AnyObject & Perceptible {
            self.init(wrappedValue: wrappedValue)
        }

        public init(projectedValue: Bindable<Value>) where Value: AnyObject & Perceptible {
            self = projectedValue
        }
    }

    @available(iOS, introduced: 13, obsoleted: 17, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(macOS, introduced: 10.15, obsoleted: 14, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(tvOS, introduced: 13, obsoleted: 17, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(watchOS, introduced: 6, obsoleted: 10, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(visionOS, unavailable)
    extension Bindable: Identifiable where Value: Identifiable {
        public var id: Value.ID {
            wrappedValue.id
        }
    }

    @available(iOS, introduced: 13, obsoleted: 17, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(macOS, introduced: 10.15, obsoleted: 14, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(tvOS, introduced: 13, obsoleted: 17, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(watchOS, introduced: 6, obsoleted: 10, message: "Use @Bindable without the 'Perception.' prefix.")
    @available(visionOS, unavailable)
    extension Bindable: Sendable where Value: Sendable {}

    @available(
        iOS,
        introduced: 13,
        obsoleted: 17,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        macOS,
        introduced: 10.15,
        obsoleted: 14,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        tvOS,
        introduced: 13,
        obsoleted: 17,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(
        watchOS,
        introduced: 6,
        obsoleted: 10,
        message: "Use @Bindable without the 'Perception.' prefix."
    )
    @available(visionOS, unavailable)
    extension Bindable {
        public subscript<Subject>(
            dynamicMember keyPath: ReferenceWritableKeyPath<Value, Subject>
        ) -> Binding<Subject> where Value: AnyObject {
            // SAFETY: SwiftUI reads and writes a binding on the main actor, where the original's binding did too.
            nonisolated(unsafe) let object = wrappedValue
            // SAFETY: a key path is immutable; only the main actor uses it, through the binding.
            nonisolated(unsafe) let keyPath = keyPath
            return Binding(
                get: { unsafe object[keyPath: keyPath] },
                set: { unsafe object[keyPath: keyPath] = $0 }
            )
        }
    }
#endif
