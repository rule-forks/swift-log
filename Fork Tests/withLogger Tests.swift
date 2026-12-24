import InMemoryLogging
import Logging
import Testing

@Suite struct `withLogger Tests` {
    struct Failure: Swift.Error, Equatable { let code: Int }

    let logger = Logger(label: "bound", factory: { _ in SwiftLogNoOpLogHandler() })

    @Test func `a typed error leaves each form with its type and restores the logger`() async {
        let before = Logger.current.label
        #expect(throws: Failure(code: 1)) {
            try withLogger(logger) { bound throws(Failure) in
                #expect(bound.label == "bound")
                #expect(Logger.current.label == "bound")
                throw Failure(code: 1)
            }
        }
        await #expect(throws: Failure(code: 2)) {
            try await withLogger(logger) { _ async throws(Failure) in
                await Task.yield()
                #expect(Logger.current.label == "bound")
                throw Failure(code: 2)
            }
        }
        #expect(Logger.current.label == before)
    }

    @Test func `the value of the operation is returned`() async {
        #expect(withLogger(logger) { $0.label } == "bound")
        #expect(await withLogger(logger) { bound async in bound.label } == "bound")
        #expect(withLogger(handler: InMemoryLogHandler(), metadata: ["a": "b"]) { $0.handler.metadata } == ["a": "b"])
    }

    @MainActor @Test func `the operation stays on the actor of its caller`() async {
        await withLogger(logger) { _ async in MainActor.assertIsolated() }
    }
}
