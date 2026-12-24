import InMemoryLogging
import Logging
import Testing

extension MultiplexLogHandler {
    @Suite struct Tests {
        static func handler(_ provided: Logger.Metadata?) -> InMemoryLogHandler {
            var handler = InMemoryLogHandler()
            handler.metadataProvider = provided.map { value in Logger.MetadataProvider { value } }
            return handler
        }

        @Test func `the provider merges those of the handlers and then its own`() {
            let own = Logger.MetadataProvider { ["key": "own"] }
            #expect(MultiplexLogHandler([Self.handler(nil)]).metadataProvider == nil)
            #expect(MultiplexLogHandler([Self.handler(nil), Self.handler(nil)]).metadataProvider == nil)
            #expect(MultiplexLogHandler([Self.handler(["key": "a"])]).metadataProvider?.get() == ["key": "a"])
            #expect(MultiplexLogHandler([Self.handler(nil)], metadataProvider: own).metadataProvider?.get() == ["key": "own"])
            #expect(
                MultiplexLogHandler([Self.handler(["key": "a", "a": "a"]), Self.handler(["key": "b", "b": "b"])])
                    .metadataProvider?.get() == ["key": "b", "a": "a", "b": "b"]
            )
            #expect(
                MultiplexLogHandler([Self.handler(["key": "a", "a": "a"])], metadataProvider: own)
                    .metadataProvider?.get() == ["key": "own", "a": "a"]
            )
        }
    }
}
