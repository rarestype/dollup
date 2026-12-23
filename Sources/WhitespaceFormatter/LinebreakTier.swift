enum LinebreakTier: Comparable {
    case block
    case decorator
    case `where`
    case inline
    case angles
    case `subscript`
    case typeSugar
    case string
}
extension LinebreakTier {
    var direction: Direction {
        switch self {
        case .block: .rtl
        case .decorator: .rtl
        case .where: .ltr
        case .inline: .ltr
        case .angles: .ltr
        case .subscript: .rtl
        case .typeSugar: .ltr
        case .string: .ltr
        }
    }
}
extension LinebreakTier: CustomStringConvertible {
    var description: String {
        switch self {
        case .block: "block"
        case .decorator: "decorator"
        case .where: "where"
        case .inline: "inline"
        case .angles: "angles"
        case .subscript: "subscript"
        case .typeSugar: "type sugar"
        case .string: "string"
        }
    }
}
