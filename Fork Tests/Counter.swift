import Perception

@Perceptible
final class Counter: @unchecked Sendable {
    var count = 0
    @PerceptionIgnored var ignored = 0
}
