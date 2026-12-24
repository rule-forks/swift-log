import Logging
import Testing

@Suite struct `Logger.Level Tests` {
    @Test func `each level orders against each level as it is declared`() {
        for (left, lower) in Logger.Level.allCases.enumerated() {
            for (right, upper) in Logger.Level.allCases.enumerated() {
                #expect((lower < upper) == (left < right))
            }
        }
    }
}
