import Observation

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions {

    enum Source {
        case elements(Observations<Element, Failure>)
        case iterations(Observations<Iteration, Failure>)
    }
}
