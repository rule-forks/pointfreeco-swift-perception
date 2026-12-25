import Perception
import Testing

/// What Point-Free's own tests do not reach, and the fork gives as Point-Free's library does.
@Suite
struct `PerceptionRegistrar Tests` {
    @Test
    func `a caller that knows a model only as Perceptible tracks and mutates it`() {
        let model = Counter()
        let registrar = PerceptionRegistrar()
        let changes = Changes()
        withPerceptionTracking {
            access(model, \.count, registrar)
        } onChange: {
            changes.count += 1
        }
        #expect(mutate(model, \.count, registrar) { 7 } == 7)
        #expect(changes.count == 1)
    }

    @Test
    func `two registrars are equal and hash alike`() {
        #expect(PerceptionRegistrar() == PerceptionRegistrar(isPerceptionCheckingEnabled: false))
        #expect(Set([PerceptionRegistrar(), PerceptionRegistrar()]).count == 1)
    }

    private func access<Subject: Perceptible, Member>(
        _ subject: Subject,
        _ keyPath: KeyPath<Subject, Member>,
        _ registrar: PerceptionRegistrar
    ) {
        registrar.access(subject, keyPath: keyPath)
    }

    private func mutate<Subject: Perceptible, Member, Result>(
        _ subject: Subject,
        _ keyPath: KeyPath<Subject, Member>,
        _ registrar: PerceptionRegistrar,
        _ mutation: () -> Result
    ) -> Result {
        registrar.withMutation(of: subject, keyPath: keyPath, mutation)
    }
}
