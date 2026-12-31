import Foundation

nonisolated enum ChessParticipant: Equatable, Sendable {
    case human
    case computer
}

nonisolated protocol ChessOpponent: Sendable {
    var participant: ChessParticipant { get }
    var isReady: Bool { get }
    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move?
}

nonisolated struct HumanOpponent: ChessOpponent {
    let participant = ChessParticipant.human
    let isReady = true

    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move? {
        nil
    }
}

/// Searches with ChessMe's own engine. Stronger settings look deeper and stick closer to the best move.
nonisolated struct ComputerOpponent: ChessOpponent {
    let strength: ComputerStrength
    let participant = ChessParticipant.computer
    let isReady = true

    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move? {
        let profile = strength.searchProfile
        return await Task.detached(priority: .userInitiated) {
            ChessSearch().bestMove(in: state, using: engine, profile: profile)
        }.value
    }

    func acceptsDraw(in state: GameState, computerColor: ChessPieceColor) -> Bool {
        let whiteScore = ChessSearch().whiteCentipawns(in: state)
        let computerScore = computerColor == .white ? whiteScore : -whiteScore
        return computerScore <= -180
    }
}

enum ComputerPlayAvailability {
    static let isPlayable = true

    static let reason = "Learning gives you room. Expert looks further and plays the move it trusts."

    static let shortReason = "ChessMe searches the position on this device and plays a legal move."
}
