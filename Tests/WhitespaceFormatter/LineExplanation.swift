import Testing
import WhitespaceFormatter

@Suite struct LineExplanation {
    @Test static func WrapsLongCall() throws {
        let formatter: WhitespaceFormatter = .init {
            $0.indent.ifConfig = false
            $0.width = 30
        }
        var text: String = """
        myFunction\
        (arg1: 1, arg2: 2, arg3: 3, arg4: 4, arg5: 5, arg6: 6, arg7: 7, arg8: 8, arg9: 9)
        """
        var trace: [String] = []
        try formatter.reformat(&text, check: true) { trace.append($0) }

        #expect(trace.count == 1)
        #expect(trace[0].contains("round 1"))
        #expect(trace[0].contains("line 1"))
        #expect(trace[0].contains("width 30"))
        #expect(trace[0].contains("inline"))
        #expect(trace[0].contains("column"))
    }

    @Test static func ReportsEachRound() throws {
        let formatter: WhitespaceFormatter = .init {
            $0.indent.ifConfig = false
            $0.width = 30
        }
        var text: String = """
        myFunction\
        (arg1: other(foo: 1, bar: 2, baz: 3), arg2: 3, arg3: 4, arg4: 5, arg5: 6, arg6: 7)
        """
        var trace: [String] = []
        try formatter.reformat(&text, check: true) { trace.append($0) }

        #expect(trace.contains { $0.contains("round 1") })
        #expect(trace.contains { $0.contains("round 2") })
    }

    @Test static func NoTraceWhenFitting() throws {
        let formatter: WhitespaceFormatter = .init {
            $0.width = 96
        }
        var text: String = "let x = 1"
        var trace: [String] = []
        try formatter.reformat(&text, check: true) { trace.append($0) }

        #expect(trace.isEmpty)
    }
}
