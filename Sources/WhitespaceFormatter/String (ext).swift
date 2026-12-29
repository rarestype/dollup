extension String {
    /// Replaces CRLF and lone CR line endings with LF, matching the line endings Swift
    /// uses when it interprets source text.
    var normalizedLineEndings: String {
        guard self.utf8.contains(0x0D) else {
            return self
        }

        var normalized: String = ""
        normalized.reserveCapacity(self.utf8.count)
        for character: Character in self {
            switch character {
            case "\r\n", "\r":
                normalized.append("\n")
            default:
                normalized.append(character)
            }
        }
        return normalized
    }
    func insert(linebreaks: [Linebreak]) -> String {
        // Most linebreaking transformers do not emit linebreaks in source order
        let linebreaks: [Linebreak] = linebreaks.sorted { $0.index < $1.index }

        var linebroken: String = ""
        var i: String.Index = self.startIndex
        for j: Linebreak in linebreaks {
            linebroken += self[i ..< j.index]
            linebroken.append("\(j.type)")
            i = j.index
        }
        if  i < self.endIndex {
            linebroken += self[i ..< self.endIndex]
        }
        return linebroken
    }
}
