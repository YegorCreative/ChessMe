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
    case timeout(loser: ChessPieceColor)
    case drawByTimeoutInsufficientMaterial

    var isTerminal: Bool {
        switch self {
        case .active, .check:
            return false
        case .checkmate, .stalemate, .drawByFiftyMoveRule, .drawByThreefoldRepetition,
             .drawByInsufficientMaterial, .resigned, .drawByAgreement,
             .timeout, .drawByTimeoutInsufficientMaterial:
            return true
        }
    }

    var winner: ChessPieceColor? {
        switch self {
        case .checkmate(let winner):
            return winner
        case .resigned(let loser), .timeout(let loser):
            return loser.nextTurn
        case .active, .check, .stalemate, .drawByFiftyMoveRule, .drawByThreefoldRepetition,
             .drawByInsufficientMaterial, .drawByAgreement, .drawByTimeoutInsufficientMaterial:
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
        case .timeout(let loser):
            let winner = loser.nextTurn.displayName
            return "\(loser.displayName) ran out of time. \(winner) wins."
        case .drawByTimeoutInsufficientMaterial:
            return "Time ran out. Draw by insufficient material."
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
        case .drawByFiftyMoveRule, .drawByThreefoldRepetition, .drawByInsufficientMaterial, .drawByAgreement, .drawByTimeoutInsufficientMaterial:
            return "Draw"
        case .resigned(let loser):
            return loser == .white ? "White resigned" : "Black resigned"
        case .timeout:
            return "Time's up"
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
        case .timeout(let loser):
            return "\(loser.displayName) ran out of time. \(loser.nextTurn.displayName) wins."
        case .drawByTimeoutInsufficientMaterial:
            return "Time ran out, but the opponent doesn't have enough material to checkmate."
        }
    }
}
