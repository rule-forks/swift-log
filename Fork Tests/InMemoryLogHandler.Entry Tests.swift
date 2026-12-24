import InMemoryLogging
import Logging
import Testing

extension InMemoryLogHandler.Entry {
    @Suite struct Tests {
        struct First: Swift.Error, CustomStringConvertible { let description: String }
        struct Second: Swift.Error, CustomStringConvertible { let description: String }

        static func entry(_ error: (any Swift.Error)?) -> InMemoryLogHandler.Entry {
            InMemoryLogHandler.Entry(level: .error, message: "message", error: error, metadata: [:])
        }

        @Test func `entries are equal when their errors have one type and one text`() {
            #expect(Self.entry(nil) == Self.entry(nil))
            #expect(Self.entry(First(description: "a")) == Self.entry(First(description: "a")))
            #expect(Self.entry(First(description: "a")) != Self.entry(First(description: "b")))
            #expect(Self.entry(First(description: "a")) != Self.entry(Second(description: "a")))
            #expect(Self.entry(First(description: "a")) != Self.entry(nil))
        }

        @Test func `entries of many tasks are all kept`() async {
            let handler = InMemoryLogHandler()
            await withTaskGroup(of: Void.self) { group in
                for index in 0..<100 {
                    group.addTask {
                        handler.log(
                            event: LogEvent(
                                level: .info,
                                message: "\(index)",
                                metadata: nil,
                                source: nil,
                                file: "",
                                function: "",
                                line: 0
                            )
                        )
                    }
                }
            }
            #expect(Set(handler.entries.map(\.message.description)) == Set((0..<100).map(String.init)))
        }
    }
}
