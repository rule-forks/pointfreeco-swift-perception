import Perception
import Testing

/// What Point-Free's own tests do not reach, and the fork gives as Point-Free's library does.
@Suite
struct `Perceptions Tests` {
    @Test
    func `a sequence gives the value at the start and after each change`() async {
        let model = Counter()
        var counts = Perceptions { model.count }.makeAsyncIterator()
        #expect(await counts.next() == 0)
        model.count = 1
        #expect(await counts.next() == 1)
        model.count += 1
        #expect(await counts.next() == 2)
    }

    @Test
    func `a sequence ends where its closure says finish`() async {
        let model = Counter()
        let counts = Perceptions<Int, Never>.untilFinished { model.count < 3 ? .next(model.count) : .finish }
        var seen: [Int] = []
        for await count in counts {
            seen.append(count)
            model.count += 1
        }
        #expect(seen == [0, 1, 2])
    }

    @Test
    func `a sequence ends with the error of its closure`() async {
        let model = Counter()
        let counts = Perceptions { () throws(Limit) in
            if model.count > 0 { throw Limit() }
            return model.count
        }
        var iterator = counts.makeAsyncIterator()
        await #expect(throws: Never.self) { try await iterator.next() }
        model.count = 1
        await #expect(throws: Limit.self) { try await iterator.next() }
    }

    @Test
    func `a sequence whose closure threw or finished stays at its end`() async throws {
        let model = Counter()
        var failing = Perceptions { () throws(Limit) -> Int in throw Limit() }.makeAsyncIterator()
        await #expect(throws: Limit.self) { try await failing.next() }
        #expect(try await failing.next() == nil)
        var finished = Perceptions<Int, Never>.untilFinished { model.count == 0 ? .finish : .next(1) }.makeAsyncIterator()
        #expect(await finished.next() == nil)
        model.count = 1
        #expect(await finished.next() == nil)
    }

    @Test
    func `a sequence ends when its task is cancelled`() async {
        let model = Counter()
        let task = Task {
            var seen = 0
            for await _ in Perceptions<Int, Never>.untilFinished({ .next(model.count) }) {
                seen += 1
                withUnsafeCurrentTask { $0?.cancel() }
            }
            return seen
        }
        #expect(await task.value == 1)
    }

    @Test @MainActor
    func `the closure runs on the actor it was made on`() async {
        let counts = Perceptions<Int, Never>.untilFinished {
            MainActor.assertIsolated()
            return .next(1)
        }
        var iterator = counts.makeAsyncIterator()
        #expect(await iterator.next() == 1)
    }
}
