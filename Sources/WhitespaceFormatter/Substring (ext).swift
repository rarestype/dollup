extension Substring {
    /// True for the ASCII whitespace bytes recognized by the Swift lexer as horizontal
    /// whitespace: space, tab, vertical tab, and formfeed.
    static func isLayoutWhitespace(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x09, 0x0B, 0x0C, 0x20:
            true
        default:
            false
        }
    }

    /// The first scalar that is not horizontal whitespace.
    func firstIndexNotLayoutWhitespace() -> String.Index? {
        self.unicodeScalars.firstIndex(where: { !Self.isLayoutWhitespace($0) })
    }

    /// The index immediately after the last scalar that is not horizontal whitespace.
    func endIndexAfterLayoutWhitespaceTrim() -> String.Index? {
        guard
        let last: String.Index = self.unicodeScalars.lastIndex(
            where: { !Self.isLayoutWhitespace($0) }
        ) else {
            return nil
        }
        return self.unicodeScalars.index(after: last)
    }

    /// The last scalar that is not horizontal whitespace.
    func lastIndexNotLayoutWhitespace() -> String.Index? {
        self.unicodeScalars.lastIndex(where: { !Self.isLayoutWhitespace($0) })
    }

    /// The number of horizontal whitespace scalars at the start of the slice.
    func layoutWhitespacePrefixCount() -> Int {
        self.unicodeScalars.prefix(while: Self.isLayoutWhitespace).count
    }
}
