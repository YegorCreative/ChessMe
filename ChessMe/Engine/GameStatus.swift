import Foundation

nonisolated enum GameStatus: Hashable, Codable, Sendable {
    case active
    case check
    case checkmate(winner: ChessPieceColor)
    case stalemate
    case drawByFiftyMoveRule
    case drawByThreefoldRepetition
    case drawByInsufficientMaterial
    case resigned(loser: ChessPieceColor)
    case drawByAgreement

    var isTerminal: Bool {
        switch self {
        case .active, .check:
            return false
        case .checkmate, .stalemate, .drawByFiftyMoveRule, .drawByThreefoldRepetition,
             .drawByInsufficientMaterial, .resigned, .drawByAgreement:
            return true
        }
    }

    var winner: ChessPieceColor? {
        switch self {
        case .checkmate(let winner):
            return winner
        case .resigned(let loser):
            return loser.nextTurn
        case .active, .check, .stalemate, .drawByFiftyMoveRule, .drawByThreefoldRepetition,
             .drawByInsufficientMaterial, .drawByAgreement:
            return nil
        }
    }

    func displayText(sideToMove: ChessPieceColor) -> String {
        switch self {
        case .active:
            return sideToMove == .white ? "White to move" : "Black to move"
        case .check:
            return sideToMove == .white ? "White is in check" : "Black is in check"
        case .checkmate(let winner):
            return winner == .white ? "Checkmate. White wins." : "Checkmate. Black wins."
        case .stalemate:
            return "Stalemate. Draw."
        case .drawByFiftyMoveRule:
            return "Draw by fifty-move rule."
        case .drawByThreefoldRepetition:
            return "Draw by threefold repetition."
        case .drawByInsufficientMaterial:
            return "Draw by insufficient material."
        case .resigned(let loser):
            return loser == .white ? "White resigned. Black wins." : "Black resigned. White wins."
        case .drawByAgreement:
            return "Draw agreed."
        }
    }

    var resultTitle: String {
        switch self {
        case .active:
            return "In play"
        case .check:
            return "Check"
        case .checkmate:
            return "Checkmate"
        case .stalemate:
            return "Stalemate"
        case .drawByFiftyMoveRule, .drawByThreefoldRepetition, .drawByInsufficientMaterial, .drawByAgreement:
            return "Draw"
        case .resigned(let loser):
            return loser == .white ? "White resigned" : "Black resigned"
        }
    }

    var resultDetail: String? {
        switch self {
        case .active, .check:
            return nil
        case .checkmate(let winner):
            return winner == .white ? "White wins" : "Black wins"
        case .stalemate:
            return "Draw"
        case .drawByFiftyMoveRule:
            return "Fifty-move rule"
        case .drawByThreefoldRepetition:
            return "Threefold repetition"
        case .drawByInsufficientMaterial:
            return "Insufficient material"
        case .resigned(let loser):
            return loser == .white ? "Black wins" : "White wins"
        case .drawByAgreement:
            return "Agreed"
        }
    }
}
