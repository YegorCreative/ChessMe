import Foundation

nonisolated enum ChessParticipant: Equatable, Sendable {
    case human
    case computer
}

protocol ChessOpponent: Sendable {
    var participant: ChessParticipant { get }
    var isReady: Bool { get }
    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move?
}

struct HumanOpponent: ChessOpponent {
    let participant = ChessParticipant.human
    let isReady = true

    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move? {
        nil
    }
}

/// Prepared computer seat. Not a toy random-mover.
/// Real play waits on a native Stockfish integration decision.
struct ComputerOpponent: ChessOpponent {
    let strength: ComputerStrength
    let participant = ChessParticipant.computer
    let isReady = false

    func chooseMove(in state: GameState, using engine: ChessEngine) async -> Move? {
        _ = state
        _ = engine
        _ = strength
        return nil
    }
}

enum ComputerPlayAvailability {
    static let isPlayable = false

    static let reason = """
    ChessMe will play through Stockfish, compiled from official sources as a native engine.

    That is a real integration decision, not a package to drop in casually:
    Stockfish is GPL-3.0, and ChessMe is currently MIT. Shipping computer play means vendoring official Stockfish C++ into the Xcode project and reconciling that license.

    Until then, this mode is ready in architecture only. There is no fake opponent.
    """

    static let shortReason = "Stockfish is not integrated yet. ChessMe will not pretend to play."
}
