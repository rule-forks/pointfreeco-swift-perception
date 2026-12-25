import Perception
import Testing

/// What Point-Free's own tests do not reach, and the fork gives as Point-Free's library does.
@Suite
struct `PerceptionTracking Tests` {
    @Test
    func `a change calls the tracker once, before the value is set`() {
        let model = Counter()
        let changes = Changes()
        withPerceptionTracking {
            _ = model.count
        } onChange: {
            changes.count += 1
            changes.seen = model.count
        }
        model.count = 5
        model.count = 6
        #expect(changes.count == 1)
        #expect(changes.seen == 0)
    }

    @Test
    func `an ignored property is not tracked`() {
        let model = Counter()
        let changes = Changes()
        withPerceptionTracking {
            _ = model.ignored
        } onChange: {
            changes.count += 1
        }
        model.ignored = 1
        #expect(changes.count == 0)
    }
}
