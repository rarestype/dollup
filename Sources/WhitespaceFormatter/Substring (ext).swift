extension Substring {
    /// True for the ASCII whitespace bytes recognized by the Swift lexer as horizontal
    /// whitespace: space, tab, vertical tab, and formfeed.
    private static func isLayoutWhitespace(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x09, 0x0B, 0x0C, 0x20: true
        default: false
        }
    }

    /// The range remaining after trimming ASCII horizontal whitespace from both ends, or
    /// `nil` if the slice contains only horizontal whitespace.
    var trimmedLayoutRange: Range<String.Index>? {
        guard
        let first: String.Index = self.utf8.firstIndex(
            where: { !Self.isLayoutWhitespace($0) }
        ),
        let last: String.Index = self.utf8.lastIndex(
            where: { !Self.isLayoutWhitespace($0) }
        ) else {
            return nil
        }
        return first ..< self.utf8.index(after: last)
    }

    /// The number of horizontal whitespace bytes at the start of the slice.
    var layoutWhitespacePrefixCount: Int {
        self.utf8.prefix(while: Self.isLayoutWhitespace).count
    }
}
