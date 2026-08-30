import Testing
@testable import ChessMe

struct MoveGenerationTests {
    private let engine = ChessEngine()

    @Test func startingPositionHasExactly20LegalMoves() {
        let moves = engine.legalMoves(in: .standard)
        #expect(moves.count == 20)
    }

    @Test func blockedRookCannotJump() {
        let state = TestPosition.state([
            "a1": "R",
            "a2": "P",
            "g1": "K",
            "g8": "k",
        ])
        let destinations = engine.legalMoves(from: TestPosition.square("a1"), in: state)
            .map(\.to.algebraic)

        #expect(!destinations.contains("a3"))
        #expect(!destinations.contains("a4"))
        #expect(!destinations.contains("a8"))
        #expect(Set(destinations) == ["b1", "c1", "d1", "e1", "f1"])
    }

    @Test func blockedBishopCannotJump() {
        let state = TestPosition.state([
            "c1": "B",
            "d2": "P",
            "e1": "K",
            "e8": "k",
        ])
        let destinations = engine.legalMoves(from: TestPosition.square("c1"), in: state)
            .map(\.to.algebraic)

        #expect(!destinations.contains("e3"))
        #expect(!destinations.contains("f4"))
        #expect(Set(destinations) == ["a3", "b2"])
    }

    @Test func knightCanJumpAndMovesInLShape() {
        let moves = engine.legalMoves(from: TestPosition.square("b1"), in: .standard)

        #expect(Set(moves.map(\.to.algebraic)) == ["a3", "c3"])
        #expect(!moves.containsMove(from: "b1", to: "b3"))
        #expect(!moves.containsMove(from: "b1", to: "c2"))
        #expect(!moves.containsMove(from: "b1", to: "d2"))
    }

    @Test func pawnSingleAndDoublePushAndCaptures() {
        let startMoves = engine.legalMoves(from: TestPosition.square("e2"), in: .standard)
        #expect(Set(startMoves.map(\.to.algebraic)) == ["e3", "e4"])
        #expect(!startMoves.containsMove(from: "e2", to: "e5"))
        #expect(!startMoves.containsMove(from: "e2", to: "d3"))

        let captureState = TestPosition.state([
            "e4": "P",
            "d5": "p",
            "e5": "p",
            "e1": "K",
            "e8": "k",
        ])
        let pawnMoves = engine.legalMoves(from: TestPosition.square("e4"), in: captureState)

        #expect(pawnMoves.containsMove(from: "e4", to: "d5"))
        #expect(!pawnMoves.containsMove(from: "e4", to: "e5"))
        #expect(!pawnMoves.containsMove(from: "e4", to: "f5"))
        #expect(Set(pawnMoves.map(\.to.algebraic)) == ["d5"])
    }

    @Test func kingCannotMoveIntoCheck() {
        let state = TestPosition.state([
            "e1": "K",
            "h2": "r",
            "e8": "k",
        ])
        let destinations = engine.legalMoves(from: TestPosition.square("e1"), in: state)
            .map(\.to.algebraic)

        #expect(!destinations.contains("d2"))
        #expect(!destinations.contains("e2"))
        #expect(!destinations.contains("f2"))
        #expect(Set(destinations) == ["d1", "f1"])
    }

    @Test func moveCannotExposeOwnKingToCheck() {
        let state = TestPosition.state([
            "e1": "K",
            "e2": "B",
            "e8": "r",
        ])
        let bishopMoves = engine.legalMoves(from: TestPosition.square("e2"), in: state)

        #expect(bishopMoves.isEmpty)
        #expect(engine.isInCheck(.white, in: state) == false)
    }

    @Test func kingCannotCaptureProtectedPiece() {
        let state = TestPosition.state([
            "e4": "K",
            "d5": "q",
            "e6": "p",
            "h8": "k",
        ])
        let moves = engine.legalMoves(in: state)

        #expect(!moves.containsMove(from: "e4", to: "d5"))
        #expect(engine.isInCheck(.white, in: state))
    }

    @Test func checkDetection() {
        let safe = TestPosition.state([
            "e1": "K",
            "e8": "k",
        ])
        let checked = TestPosition.state([
            "e1": "K",
            "e5": "q",
            "a8": "k",
        ])

        #expect(engine.isInCheck(.white, in: safe) == false)
        #expect(engine.isInCheck(.white, in: checked))
        #expect(engine.isInCheck(.black, in: checked) == false)
    }

    @Test func capturingCheckingPieceIsLegalWhenUnprotected() {
        let state = TestPosition.state([
            "e1": "K",
            "e2": "q",
            "a8": "k",
        ])
        let moves = engine.legalMoves(in: state)

        #expect(engine.isInCheck(.white, in: state))
        #expect(moves.containsMove(from: "e1", to: "e2"))
    }
}
