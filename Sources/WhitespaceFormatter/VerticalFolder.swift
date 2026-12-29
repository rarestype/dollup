import SwiftSyntax

protocol VerticalFolder {
    var separator: TriviaPiece { get }
    /// Returns `true` if the node should be pulled up with a ``separator`` between it and the
    /// previous token, `false` if it should be pulled up with no whitespace between it and the
    /// previous token, or `nil` if it should not be pulled up at all.
    func fold(_ node: TokenSyntax) -> Bool?
}
extension VerticalFolder {
    func rewrite(_ node: some SyntaxProtocol) -> String {
        var settled: [TokenSyntax] = []
        var pending: TokenSyntax? = nil
        for node: TokenSyntax in node.tokens(viewMode: .sourceAccurate) {
            var current: TokenSyntax = node.detached
            if  let separator: Bool = self.fold(node) {
                Self.align(
                    &pending,
                    &current,
                    separator: separator ? self.separator : nil
                )
            }

            if  let pending: TokenSyntax {
                settled.append(pending)
            }
            pending = current
        }
        if  let pending: TokenSyntax {
            settled.append(pending)
        }

        return settled.lazy.map(\.description).joined()
    }
}
extension VerticalFolder {
    /// Pulls “up” the node by removing newlines between it and the previous token. If this
    /// would result in no whitespace between the two tokens, a single instance of ``separator``
    /// is inserted instead, if it is non-nil.
    private static func align(
        _ pending: inout TokenSyntax?,
        _ current: inout TokenSyntax,
        separator: TriviaPiece?
    ) {
        if  let i: Int = Self.cutTrivia(current.leadingTrivia) {
            //  if the line comment has a newline after it, it could be end of file, but how?
            if  i >= current.leadingTrivia.endIndex {
                fatalError("line comment at end of leading trivia?!?!")
            }

            let keptTrivia: Trivia  = .init(pieces: current.leadingTrivia[...i])
            let newTrivia: Trivia
            switch current.leadingTrivia[i] {
            case .carriageReturnLineFeeds, .newlines:
                newTrivia = keptTrivia
            default:
                if  let separator: TriviaPiece {
                    newTrivia = keptTrivia.appending(separator)
                } else {
                    newTrivia = keptTrivia
                }
            }

            current.leadingTrivia = newTrivia
        } else if
            let previous: TokenSyntax = pending,
            let separator: TriviaPiece = separator {
            // either all trivia is to be removed, or there was no trivia to begin with.
            // check the previous token to see if it has trailing whitespace, if not, insert a
            // a space before the node
            let padding: Trivia
            if  case .spaces = separator,
                case .spaces? = previous.trailingTrivia.pieces.last {
                padding = []
            } else if
                case .spaces = separator, current.leadingTrivia.isEmpty {
                padding = []
            } else {
                padding = [separator]
            }

            current.leadingTrivia = padding

            // if the previous token ends with a line comment, and we’re padding with spaces,
            // we need to turn that line comment into a block comment
            lookback:
            if  case .spaces = separator,
                let last: Int = previous.trailingTrivia.pieces.indices.last {
                let newComment: TriviaPiece
                switch previous.trailingTrivia.pieces[last] {
                case .docLineComment(let text):
                    newComment = .docBlockComment(Self.wrapComment(doc: true, text))
                case .lineComment(let text):
                    newComment = .blockComment(Self.wrapComment(doc: false, text))
                default:
                    break lookback
                }

                let keptTrivia: Trivia = .init(pieces: previous.trailingTrivia[..<last])
                pending?.trailingTrivia = keptTrivia.appending(newComment)
            }
        } else {
            current.leadingTrivia = []
        }
    }

    /// Returns the index of the last trivia piece to keep, or `nil` if all trivia pieces should
    /// be removed.
    private static func cutTrivia(_ pieces: Trivia) -> Int? {
        for i: Int in pieces.indices.reversed() {
            switch pieces[i] {
            case .backslashes: return i
            case .blockComment: return i
            case .carriageReturns: continue
            case .carriageReturnLineFeeds: continue
            case .docBlockComment: return i
            case .docLineComment: return pieces.index(after: i)
            case .formfeeds: return i
            case .lineComment: return pieces.index(after: i)
            case .newlines: continue
            case .pounds: return i
            case .spaces: continue
            case .tabs: continue
            case .unexpectedText: return i
            case .verticalTabs: continue
            }
        }
        return nil
    }

    private static func wrapComment(doc: Bool, _ text: String) -> String {
        var depth: Int = 0
        var deficit: Int = 0
        var openings: Int = 0
        var closings: Int = 0
        var danglingSlash: Bool = false

        let utf8: Substring.UTF8View = text.utf8.dropFirst(doc ? 3 : 2)
        var i: String.Index = utf8.startIndex
        while i < utf8.endIndex {
            let next: String.Index = utf8.index(after: i)
            if  next < utf8.endIndex {
                switch (utf8[i], utf8[next]) {
                // '/*'
                case (0x2F, 0x2A):
                    depth += 1
                    openings += 1
                    danglingSlash = false
                    i = utf8.index(after: next)
                    continue

                // '*/'
                case (0x2A, 0x2F):
                    depth -= 1
                    closings += 1
                    deficit = min(deficit, depth)
                    danglingSlash = false
                    i = utf8.index(after: next)
                    continue

                default:
                    break
                }
            }

            // '/'
            danglingSlash = utf8[i] == 0x2F
            i = next
        }

        var wrapped: String = doc ? "/**" : "/*"
        // '/**' ends with an unconsumed '*', so anything starting with '/' (either an
        // injected '/*' for a negative deficit, or text beginning with '/') would form '/**/'
        // and close the doc comment immediately
        if  doc, deficit < 0 || utf8.first == 0x2F {
            wrapped.append(" ")
        }
        for _: Int in 0 ..< abs(deficit) {
            wrapped += "/*"
        }

        wrapped += text[utf8.startIndex...]

        // an unconsumed trailing '/' would combine with the appended '*/' to form a nested '/*'
        if  danglingSlash {
            wrapped.append(" ")
        }

        // plus one for the initial opening tag
        for _: Int in 0 ..< abs(deficit) + openings - closings + 1 {
            wrapped += "*/"
        }

        return wrapped
    }
}
