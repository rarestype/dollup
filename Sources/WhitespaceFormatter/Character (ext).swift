extension Character {
    /// True for the line breaks recognized by the Swift lexical grammar: LF, CR, and CRLF.
    var isSwiftNewline: Bool {
        self == "\n" || self == "\r" || self == "\r\n"
    }
}
