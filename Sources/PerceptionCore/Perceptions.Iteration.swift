import Observation

@available(iOS, deprecated: 26, renamed: "Observations")
@available(macOS, deprecated: 26, renamed: "Observations")
@available(watchOS, deprecated: 26, renamed: "Observations")
@available(tvOS, deprecated: 26, renamed: "Observations")
extension Perceptions {
    public enum Iteration: Sendable {
        case next(Element)
        case finish
    }
}
