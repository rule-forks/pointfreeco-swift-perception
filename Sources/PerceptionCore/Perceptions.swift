import Observation

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
public struct Perceptions<Element: Sendable, Failure: Error>: AsyncSequence, Sendable {
    let source: Source
}

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions {

    public init(
        @_inheritActorContext _ emit: @escaping @isolated(any) @Sendable () throws(Failure) -> Element
    ) {
        self.init(source: .elements(Observations(emit)))
    }

    public static func untilFinished(
        @_inheritActorContext _ emit: @escaping @isolated(any) @Sendable () throws(Failure) -> Iteration
    ) -> Perceptions<Element, Failure> {
        .init(source: .iterations(Observations(emit)))
    }

    public func makeAsyncIterator() -> Iterator {
        switch source {
        case .elements(let elements): Iterator(source: .elements(elements.makeAsyncIterator()))
        case .iterations(let iterations): Iterator(source: .iterations(iterations.makeAsyncIterator()))
        }
    }
}
