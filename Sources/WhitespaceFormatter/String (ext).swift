extension String {
    /// Replaces CRLF and lone CR line endings with LF, matching the line endings Swift
    /// uses when it interprets source text.
    var normalizedLineEndings: String {
        guard self.utf8.contains(0x0D) else { // '\r'
            return self
        }

        var normalized: [UInt8] = []
        normalized.reserveCapacity(self.utf8.count)
        let bytes: String.UTF8View = self.utf8
        var i: String.Index = bytes.startIndex
        while i < bytes.endIndex {
            let byte: UInt8 = bytes[i]
            if  byte == 0x0D { // '\r'
                normalized.append(0x0A) // '\n'
                let next: String.Index = bytes.index(after: i)
                if  next < bytes.endIndex, bytes[next] == 0x0A { // '\n'
                    i = bytes.index(after: next)
                } else {
                    i = next
                }
            } else {
                normalized.append(byte)
                i = bytes.index(after: i)
            }
        }
        return String(decoding: normalized, as: UTF8.self)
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
