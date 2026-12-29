import Testing
import WhitespaceFormatter

@Suite struct UnicodeBoundaryTests {
    @Test static func LineSeparatorsAreNotLineBreaks() throws {
        let inputs: [String] = [
            "// hello\u{2028}let x = 1\n",
            "let s = \"hello\u{2028}world\"\n",
            "/* hello\u{2029}world */\n",
            "// hello\u{000B}let x = 1\n",
        ]
        for input: String in inputs {
            try #expect(WhitespaceFormatter.reformat(input) == input)
        }
    }

    @Test static func CombiningMarksInBlockComments() throws {
        let input: String = "/*\n \u{0301}hello\nhello \u{0301}\n\u{00A0}wide\n*/\n"
        try #expect(WhitespaceFormatter.reformat(input) == input)
    }

    @Test static func CombiningMarkAfterMultilineIndent() throws {
        let input: String = "let x = \"\"\"\n    \u{0301}hello\n    \"\"\"\n"
        let expected: String = "let x = \"\"\"\n\u{0301}hello\n\"\"\"\n"
        try #expect(WhitespaceFormatter.reformat(input) == expected)
    }

    @Test static func CarriageReturnOnlySourceIsIdempotent() throws {
        let input: String = "struct S {\r    let x: Int }\r"
        let expected: String = "struct S {\n    let x: Int\n}\n"
        try #expect(WhitespaceFormatter.reformat(input) == expected)
    }

    @Test static func CarriageReturnsInMultilineStringNormalize() throws {
        let expected: String = "let s = \"\"\"\nhello\nworld\n\"\"\"\n"
        for separator: String in ["\r", "\r\n"] {
            let input: String = "let s = \"\"\"\nhello\(separator)world\n\"\"\"\n"
            try #expect(WhitespaceFormatter.reformat(input) == expected)
        }
    }
}
