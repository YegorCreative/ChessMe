import Testing
@testable import ChessMe

struct SANTests {
    private let engine = ChessEngine()

    @Test func sanForNormalPawnAndPieceMoves() {
        #expect(san("e2", "e4") == "e4")
        #expect(san("g1", "f3") == "Nf3")
    }

    @Test func sanForCapture() {
        let state = TestPosition.state([
            "e1": "K",
            "d4": "B",
            "e5": "p",
            "e8": "k",
        ])
        let move = engine.move(
            from: TestPosition.square("d4"),
            to: TestPosition.square("e5"),
            on: state
        )!
        #expect(engine.san(for: move, in: state) == "Bxe5")
    }

    @Test func sanForPawnCapture() {
        let state = TestPosition.state([
            "e1": "K",
            "e4": "P",
            "d5": "p",
            "e8": "k",
        ])
        let move = engine.move(
            from: TestPosition.square("e4"),
            to: TestPosition.square("d5"),
            on: state
        )!
        #expect(engine.san(for: move, in: state) == "exd5")
    }

    @Test func sanForCastling() {
        let kingside = TestPosition.state(
            [
                "e1": "K",
                "h1": "R",
                "e8": "k",
            ],
            castlingRights: .whiteKingside
        )
        let kingsideMove = engine.move(
            from: TestPosition.square("e1"),
            to: TestPosition.square("g1"),
            on: kingside
        )!
        #expect(engine.san(for: kingsideMove, in: kingside) == "O-O")

        let queenside = TestPosition.state(
            [
                "e1": "K",
                "a1": "R",
                "e8": "k",
            ],
            castlingRights: .whiteQueenside
        )
        let queensideMove = engine.move(
            from: TestPosition.square("e1"),
            to: TestPosition.square("c1"),
            on: queenside
        )!
        #expect(engine.san(for: queensideMove, in: queenside) == "O-O-O")
    }

    @Test func sanForPromotion() {
        let state = TestPosition.state([
            "a7": "P",
            "h1": "K",
            "c5": "k",
        ])
        let move = engine.move(
            from: TestPosition.square("a7"),
            to: TestPosition.square("a8"),
            promotion: .queen,
            on: state
        )!
        #expect(engine.san(for: move, in: state) == "a8=Q")
    }

    @Test func sanForCheck() {
        let state = TestPosition.state([
            "e1": "K",
            "d1": "Q",
            "e8": "k",
        ])
        let move = engine.move(
            from: TestPosition.square("d1"),
            to: TestPosition.square("e2"),
            on: state
        )!
        #expect(engine.san(for: move, in: state) == "Qe2+")
    }

    @Test func sanForCheckmate() {
        var game = ChessGame()
        game.play("f2", "f3")
        game.play("e7", "e5")
        game.play("g2", "g4")
        game.play("d8", "h4")
        #expect(game.playedMoves.last?.san == "Qh4#")
    }

    @Test func sanDisambiguatesSameTypePieces() {
        let state = TestPosition.state([
            "e1": "K",
            "d3": "N",
            "d5": "N",
            "e8": "k",
        ])
        let move = engine.move(
            from: TestPosition.square("d3"),
            to: TestPosition.square("b4"),
            on: state
        )!
        #expect(engine.san(for: move, in: state) == "N3b4")
    }

    private func san(_ from: String, _ to: String) -> String {
        let move = engine.move(
            from: TestPosition.square(from),
            to: TestPosition.square(to),
            on: .standard
        )!
        return engine.san(for: move, in: .standard)
    }
}
