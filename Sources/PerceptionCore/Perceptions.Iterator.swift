import Observation

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions {

    public struct Iterator: AsyncIteratorProtocol {
        var source: Source
    }
}

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions.Iterator {

    public mutating func next(
        isolation iterationIsolation: isolated (any Actor)? = #isolation
    ) async throws(Failure) -> Element? {
        switch source {
        case .elements(var elements):
            defer { source = .elements(elements) }
            return try await elements.next(isolation: iterationIsolation)

        case .iterations(var iterations):
            guard case .next(let element) = try await iterations.next(isolation: iterationIsolation) else {
                source = .finished
                return nil
            }
            source = .iterations(iterations)
            return element

        case .finished:
            return nil
        }
    }

    public mutating func next() async throws(Failure) -> Element? {
        try await next(isolation: nil)
    }
}
