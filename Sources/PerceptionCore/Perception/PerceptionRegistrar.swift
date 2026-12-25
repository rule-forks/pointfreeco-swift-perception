public import Observation

@available(iOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(macOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(watchOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(tvOS, deprecated: 26, renamed: "ObservationRegistrar")
public struct PerceptionRegistrar: Sendable {
    #if DEBUG
        public let _isPerceptionCheckingEnabled: Bool
    #endif

    @usableFromInline
    let registrar = ObservationRegistrar()

    public init(isPerceptionCheckingEnabled: Bool = true) {
        #if DEBUG
            _isPerceptionCheckingEnabled = isPerceptionCheckingEnabled
        #endif
    }
}

extension PerceptionRegistrar {
    @inlinable
    public func access<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        registrar.access(subject, keyPath: keyPath)
    }

    @inlinable
    public func willSet<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        registrar.willSet(subject, keyPath: keyPath)
    }

    @inlinable
    public func didSet<Subject: Observable, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        registrar.didSet(subject, keyPath: keyPath)
    }

    @inlinable
    public func withMutation<Subject: Observable, Member, T>(
        of subject: Subject,
        keyPath: KeyPath<Subject, Member>,
        _ mutation: () throws -> T
    ) rethrows -> T {
        try registrar.withMutation(of: subject, keyPath: keyPath, mutation)
    }
}

@available(iOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(macOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(watchOS, deprecated: 26, renamed: "ObservationRegistrar")
@available(tvOS, deprecated: 26, renamed: "ObservationRegistrar")
extension PerceptionRegistrar {
    @_disfavoredOverload
    #if DEBUG && canImport(SwiftUI)
        @_transparent
    #endif
    public func access<Subject: Perceptible, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        #if DEBUG && canImport(SwiftUI)
            check(keyPath)
        #endif
        func open<Observed: Observable>(_ subject: Observed) {
            registrar.access(subject, keyPath: unsafe unsafeDowncast(keyPath, to: KeyPath<Observed, Member>.self))
        }
        open(Self.observable(subject))
    }

    @_disfavoredOverload
    public func willSet<Subject: Perceptible, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        func open<Observed: Observable>(_ subject: Observed) {
            registrar.willSet(subject, keyPath: unsafe unsafeDowncast(keyPath, to: KeyPath<Observed, Member>.self))
        }
        open(Self.observable(subject))
    }

    @_disfavoredOverload
    public func didSet<Subject: Perceptible, Member>(_ subject: Subject, keyPath: KeyPath<Subject, Member>) {
        func open<Observed: Observable>(_ subject: Observed) {
            registrar.didSet(subject, keyPath: unsafe unsafeDowncast(keyPath, to: KeyPath<Observed, Member>.self))
        }
        open(Self.observable(subject))
    }

    @_disfavoredOverload
    public func withMutation<Subject: Perceptible, Member, T>(
        of subject: Subject,
        keyPath: KeyPath<Subject, Member>,
        _ mutation: () throws -> T
    ) rethrows -> T {
        func open<Observed: Observable>(_ subject: Observed) throws -> T {
            try registrar.withMutation(
                of: subject,
                keyPath: unsafe unsafeDowncast(keyPath, to: KeyPath<Observed, Member>.self),
                mutation
            )
        }
        return try open(Self.observable(subject))
    }

    @usableFromInline
    static func observable(_ subject: some Perceptible) -> any Observable {
        guard let subject = subject as? any Observable else {
            preconditionFailure("\(type(of: subject)) is Perceptible and not Observable: apply the macro @Perceptible.")
        }
        return subject
    }
}

extension PerceptionRegistrar: Codable {
    public init(from decoder: any Decoder) throws {
        self.init()
    }

    public func encode(to encoder: any Encoder) {}
}

extension PerceptionRegistrar: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        true
    }

    public func hash(into hasher: inout Hasher) {}
}
