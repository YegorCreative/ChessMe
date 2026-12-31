import Foundation
import Testing
@testable import ChessMe

@MainActor
struct ChessCoachTests {
    @Test func explanationUsesEngineFactsWithoutChangingGame() {
        var game = ChessGame()
        game.play("e2", "e4")
        game.play("d7", "d5")
        game.play("e4", "d5")
        let fen = ChessFEN.encode(game.state)

        let facts = ChessCoachFacts.make(for: game, request: .explainLastMove)
        #expect(facts.prompt.contains("exd5"))
        #expect(facts.prompt.contains("captured Black's pawn"))
        #expect(facts.prompt.contains("Engine evaluation before the move"))
        #expect(facts.prompt.contains("Engine evaluation after the move"))
        #expect(facts.prompt.contains("Engine's best move in the position before this move"))
        #expect(ChessFEN.encode(game.state) == fen)
    }

    @Test func hintIsALegalMove() {
        let game = ChessGame()
        let facts = ChessCoachFacts.make(for: game, request: .hint)
        let engine = ChessEngine()
        let legal = engine.legalMoves(in: game.state).map { engine.san(for: $0, in: game.state) }
        #expect(facts.engineMove.map { legal.contains($0) } == true)
    }

    @Test func summaryIncludesCheckmateResult() {
        var game = ChessGame()
        game.play("f2", "f3")
        game.play("e7", "e5")
        game.play("g2", "g4")
        game.play("d8", "h4")
        let facts = ChessCoachFacts.make(for: game, request: .summary)
        #expect(facts.prompt.contains("Checkmate. Black wins."))
        #expect(facts.prompt.contains("Checks and checkmates so far: 1"))
        #expect(facts.engineMove == nil)
    }
}
