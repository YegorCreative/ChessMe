import Foundation

nonisolated enum ChessPieceColor: String, CaseIterable, Codable, Hashable, Sendable {
    case white
    case black

    var displayName: String {
        self == .white ? "White" : "Black"
    }

    var nextTurn: ChessPieceColor {
        switch self {
        case .white:
            return .black
        case .black:
            return .white
        }
    }
}

nonisolated enum ChessPieceType: String, CaseIterable, Codable, Hashable, Sendable {
    case king
    case queen
    case rook
    case bishop
    case knight
    case pawn

    static let promotionTypes: [ChessPieceType] = [.queen, .rook, .bishop, .knight]

    var promotionLetter: String {
        switch self {
        case .queen:
            return "q"
        case .rook:
            return "r"
        case .bishop:
            return "b"
        case .knight:
            return "n"
        case .king, .pawn:
            return ""
        }
    }

    var sanLetter: String {
        switch self {
        case .king:
            return "K"
        case .queen:
            return "Q"
        case .rook:
            return "R"
        case .bishop:
            return "B"
        case .knight:
            return "N"
        case .pawn:
            return ""
        }
    }

    var displayName: String {
        rawValue.capitalized
    }
}

nonisolated struct ChessPiece: Identifiable, Equatable, Codable, Hashable, Sendable {
    let id: UUID
    let type: ChessPieceType
    let color: ChessPieceColor

    init(id: UUID = UUID(), type: ChessPieceType, color: ChessPieceColor) {
        self.id = id
        self.type = type
        self.color = color
    }

    func promoted(to type: ChessPieceType) -> ChessPiece {
        ChessPiece(type: type, color: color)
    }
}
