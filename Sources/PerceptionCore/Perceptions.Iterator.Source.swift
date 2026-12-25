import Observation

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions.Iterator {
    enum Source {
        case elements(Observations<Element, Failure>.Iterator)
        case iterations(Observations<Perceptions.Iteration, Failure>.Iterator)
        case finished
    }
}
