import Logging
import Synchronization
import Testing

extension StreamLogHandler {
    @Suite struct Tests {
        final class Output: TextOutputStream, Sendable {
            let text = Mutex("")

            func write(_ string: String) {
                text.withLock { $0 += string }
            }
        }

        static func line(of message: String, escapeWhitespace: Bool) -> String {
            let output = Output()
            var handler = StreamLogHandler(label: "", stream: output, metadataProvider: nil)
            handler.escapeWhitespace = escapeWhitespace
            handler.log(
                event: LogEvent(
                    level: .info,
                    message: "\(message)",
                    metadata: nil,
                    source: "s",
                    file: "",
                    function: "",
                    line: 0
                )
            )
            let text = output.text.withLock { $0 }
            guard let start = text.firstRange(of: " info: [s] ") else { return text }
            return String(text[start.upperBound...])
        }

        @Test func `each ASCII character is written as itself or as its escape`() {
            for value in UInt8.min...0x7F {
                let character = String(UnicodeScalar(value))
                let hex = String(value, radix: 16, uppercase: true)
                let whitespace = ["\n": "\\n", "\r": "\\r", "\t": "\\t"][character]
                let isControl = value < 0x20 || value == 0x7F
                let escape = isControl ? "\\x" + (value < 0x10 ? "0" : "") + hex : character
                #expect(Self.line(of: "a\(character)b", escapeWhitespace: true) == "a\(whitespace ?? escape)b\n")
                #expect(
                    Self.line(of: "a\(character)b", escapeWhitespace: false)
                        == "a\(whitespace == nil ? escape : character)b\n"
                )
            }
        }

        @Test(arguments: ["é", "e\u{301}", "👩‍👩‍👧", "\u{85}", "\u{2028}", "漢字", "\u{FFFD}"])
        func `text outside ASCII is written unchanged`(text: String) {
            let line = Self.line(of: text, escapeWhitespace: true)
            #expect(Array(line.utf8) == Array((text + "\n").utf8))
        }

        @Test func `a carriage return before a line feed is escaped as two characters`() {
            #expect(Self.line(of: "a\r\nb", escapeWhitespace: true) == "a\\r\\nb\n")
        }
    }
}
