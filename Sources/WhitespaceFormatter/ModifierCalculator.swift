import SwiftSyntax

final class ModifierCalculator: SyntaxVisitor {
    private(set) var movable: Set<AbsolutePosition>
    private let options: AttributesOptions
    /// The source text, used for measuring line lengths.
    private let text: String
    private let width: Int

    init(fold options: AttributesOptions, text: String, width: Int) {
        self.movable = []
        self.options = options
        self.text = text
        self.width = width
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: AccessorDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifier.map { [$0] } ?? [],
            keyword: node.accessorSpecifier
        )
        return .visitChildren
    }
    override func visit(_ node: ActorDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.actorKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: AssociatedTypeDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.associatedtypeKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.classKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: DeinitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.deinitKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: EnumCaseDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.caseKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.enumKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.extensionKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.funcKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: ImportDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.importKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.initKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: MacroDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.macroKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: PrecedenceGroupDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.precedencegroupKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: ProtocolDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.protocolKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.structKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: SubscriptDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.subscriptKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: TypeAliasDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.typealiasKeyword
        )
        return .visitChildren
    }
    override func visit(_ node: VariableDeclSyntax) -> SyntaxVisitorContinueKind {
        self.fold(
            attributes: node.attributes,
            modifiers: node.modifiers,
            keyword: node.bindingSpecifier
        )
        return .visitChildren
    }

    override func visit(_ node: AccessorEffectSpecifiersSyntax) -> SyntaxVisitorContinueKind {
        if  let first: TokenSyntax = node.firstToken(viewMode: .sourceAccurate) {
            self.mark(movable: first)
        }
        return .visitChildren
    }

    override func visit(_ node: FunctionEffectSpecifiersSyntax) -> SyntaxVisitorContinueKind {
        if  let first: TokenSyntax = node.firstToken(viewMode: .sourceAccurate) {
            self.mark(movable: first)
        }
        return .visitChildren
    }
}
extension ModifierCalculator {
    private func fold(
        attributes: AttributeListSyntax,
        modifiers: some Collection<DeclModifierSyntax>,
        keyword: TokenSyntax
    ) {
        let tail: (start: TokenSyntax, content: Int) = self.tail(
            modifiers: modifiers,
            keyword: keyword
        )
        let accepted: [AbsolutePosition: Bool] = self.fits(
            attributes: attributes,
            tail: tail
        )

        var shouldAppearOnNewline: Bool = true
        for attribute: AttributeListSyntax.Element in attributes {
            guard case .attribute(let attribute) = attribute else {
                shouldAppearOnNewline = true
                continue
            }

            let position: AbsolutePosition = attribute.atSign.positionAfterSkippingLeadingTrivia
            if  let fits: Bool = accepted[position] {
                if  fits {
                    if !shouldAppearOnNewline {
                        self.mark(movable: attribute.atSign)
                    }
                    shouldAppearOnNewline = false
                } else {
                    shouldAppearOnNewline = true
                }
                continue
            }

            if !shouldAppearOnNewline {
                self.mark(movable: attribute.atSign)
            }
            if  self.options.applies(to: attribute) {
                // the next token should still appear on the same line
                shouldAppearOnNewline = false
            } else if case false? = attribute.rightParen?.lacksPrecedingNewline {
                // attribute has a closing parenthesis that appears on a new line,
                // and therefore, the next token should keep flowing on the current line,
                // even if the attribute would normally force it onto the next line
                shouldAppearOnNewline = false
            } else {
                // this is an attribute that prefers to break after, not within
                shouldAppearOnNewline = true
            }
        }
        for modifier: DeclModifierSyntax in modifiers {
            if  shouldAppearOnNewline {
                shouldAppearOnNewline = false
            } else {
                self.mark(movable: modifier.name)
            }
        }
        if !shouldAppearOnNewline {
            self.mark(movable: keyword)
        }
    }

    /// Measures which trailing foldable attributes fit on the line of the declaration when
    /// folded, walking upward from the declaration’s tail.
    private func fits(
        attributes: AttributeListSyntax,
        tail: (start: TokenSyntax, content: Int)
    ) -> [AbsolutePosition: Bool] {
        var accepted: [AbsolutePosition: Bool] = [:]
        var suffix: (start: AbsolutePosition, content: Int) = (
            start: tail.start.positionAfterSkippingLeadingTrivia,
            content: tail.content
        )
        var overflowed: Bool = false

        for element: AttributeListSyntax.Element in attributes.reversed() {
            guard case .attribute(let attribute) = element else {
                break
            }
            guard self.options.applies(to: attribute) else {
                break
            }

            let position: AbsolutePosition = attribute.atSign.positionAfterSkippingLeadingTrivia
            if  overflowed {
                accepted[position] = false
                continue
            }

            let line: Int = self.joinedLineLength(
                attribute: attribute,
                suffixStart: suffix.start,
                suffixContent: suffix.content
            )
            if  line <= self.width {
                accepted[position] = true
                suffix = (
                    start: attribute.positionAfterSkippingLeadingTrivia,
                    content: self.joinedSuffixContent(
                        attribute: attribute,
                        lineLength: line
                    )
                )
            } else {
                accepted[position] = false
                overflowed = true
            }
        }

        return accepted
    }
    /// Measures the declaration’s modifiers and keyword plus the rest of the keyword’s line,
    /// folded onto the line of the first modifier.
    private func tail(
        modifiers: some Collection<DeclModifierSyntax>,
        keyword: TokenSyntax
    ) -> (start: TokenSyntax, content: Int) {
        let start: TokenSyntax = modifiers.first?.name ?? keyword
        let first: String.Index = self.index(at: start.positionAfterSkippingLeadingTrivia)
        let last: Range<String.Index> = self.lineRange(
            at: keyword.positionAfterSkippingLeadingTrivia
        )

        var content: Int = 0
        var lines: Int = 0
        var lineStart: String.Index = self.lineRange(
            at: start.positionAfterSkippingLeadingTrivia
        ).lowerBound
        while true {
            let lineEnd: String.Index = self.text[lineStart...].firstIndex(where: \.isNewline)
                ?? self.text.endIndex
            let from: String.Index
            if  lines == 0 {
                from = first
            } else {
                from = self.text[lineStart ..< lineEnd].firstIndex(where: { !$0.isWhitespace })
                    ?? lineEnd
            }
            content += self.text[from ..< lineEnd].count
            lines += 1

            if  lineStart >= last.lowerBound || lineEnd >= self.text.endIndex {
                break
            }
            lineStart = self.text.index(after: lineEnd)
        }

        return (start: start, content: content + lines - 1)
    }
    private func joinedLineLength(
        attribute: AttributeSyntax,
        suffixStart: AbsolutePosition,
        suffixContent: Int
    ) -> Int {
        let line: Range<String.Index> = self.lineRange(
            at: attribute.endPositionBeforeTrailingTrivia
        )
        let suffix: Range<String.Index> = self.lineRange(at: suffixStart)
        if  line.lowerBound == suffix.lowerBound {
            let prefixEnd: String.Index = self.index(at: suffixStart)
            return self.text[line.lowerBound ..< prefixEnd].count + suffixContent
        } else {
            return self.text[line].count + 1 + suffixContent
        }
    }
    private func joinedSuffixContent(
        attribute: AttributeSyntax,
        lineLength: Int
    ) -> Int {
        let start: String.Index = self.index(
            at: attribute.positionAfterSkippingLeadingTrivia
        )
        let first: Range<String.Index> = self.lineRange(
            at: attribute.positionAfterSkippingLeadingTrivia
        )
        let last: Range<String.Index> = self.lineRange(
            at: attribute.endPositionBeforeTrailingTrivia
        )
        if  first.lowerBound == last.lowerBound {
            let indent: Int = self.text[first.lowerBound ..< start].count
            return lineLength - indent
        } else {
            return self.text[start ..< first.upperBound].count
        }
    }
    private func lineRange(at position: AbsolutePosition) -> Range<String.Index> {
        let index: String.Index = self.index(at: position)
        let start: String.Index = self.text[..<index].lastIndex(where: \.isNewline).map {
            self.text.index(after: $0)
        } ?? self.text.startIndex
        let end: String.Index = self.text[index...].firstIndex(where: \.isNewline)
            ?? self.text.endIndex
        return start ..< end
    }
    private func index(at position: AbsolutePosition) -> String.Index {
        let utf8: String.UTF8View = self.text.utf8
        return utf8.index(utf8.startIndex, offsetBy: position.utf8Offset)
    }

    private func mark(movable node: TokenSyntax) {
        self.movable.insert(node.positionAfterSkippingLeadingTrivia)
    }
}
