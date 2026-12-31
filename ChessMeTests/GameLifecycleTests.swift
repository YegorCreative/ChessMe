import Testing
@testable import ChessMe

struct GameLifecycleTests {
    private let engine = ChessEngine()

    @Test func basicCheckmate() {
        var game = ChessGame()
        game.play("f2", "f3")
        game.play("e7", "e5")
        game.play("g2", "g4")
        game.play("d8", "h4")

        #expect(game.status == .checkmate(winner: .black))
        #expect(game.status.isTerminal)
        #expect(game.status.winner == .black)
        #expect(engine.isCheckmate(game.state))
        #expect(game.playedMoves.last?.san == "Qh4#")
    }

    @Test func stalemate() {
        let game = ChessGame(
            state: TestPosition.state(
                [
                    "a6": "K",
                    "c7": "Q",
                    "a8": "k",
                ],
                sideToMove: .black
            )
        )

        #expect(game.status == .stalemate)
        #expect(engine.isStalemate(game.state))
        #expect(game.status.displayText(sideToMove: .black) == "Stalemate. Draw.")
    }

    @Test func threefoldRepetition() {
        var game = ChessGame()
        game.play("g1", "f3")
        game.play("g8", "f6")
        game.play("f3", "g1")
        game.play("f6", "g8")
        #expect(game.status == .active)

        game.play("g1", "f3")
        game.play("g8", "f6")
        game.play("f3", "g1")
        game.play("f6", "g8")

        #expect(game.status == .drawByThreefoldRepetition)
        #expect(game.status.isTerminal)
    }

    @Test func fiftyMoveThresholdIsAutomaticDraw() {
        var game = ChessGame(
            state: TestPosition.state(
                [
                    "a1": "R",
                    "e1": "K",
                    "a8": "r",
                    "e8": "k",
                ],
                halfmoveClock: 99
            )
        )

        #expect(game.status == .active)
        game.play("a1", "a2")
        #expect(game.state.halfmoveClock == 100)
        #expect(game.status == .drawByFiftyMoveRule)
    }

    @Test func fiftyMoveClockResetsOnCapture() {
        var game = ChessGame(
            state: TestPosition.state(
                [
                    "a1": "R",
                    "a8": "r",
                    "e1": "K",
                    "e8": "k",
                ],
                halfmoveClock: 99
            )
        )

        game.play("a1", "a8")
        #expect(game.state.halfmoveClock == 0)
        #expect(game.status != .drawByFiftyMoveRule)
    }

    @Test func kingVersusKingIsInsufficientMaterial() {
        let game = ChessGame(
            state: TestPosition.state([
                "e1": "K",
                "e8": "k",
            ])
        )
        #expect(game.status == .drawByInsufficientMaterial)
    }

    @Test func kingAndBishopVersusKingIsInsufficientMaterial() {
        let game = ChessGame(
            state: TestPosition.state([
                "e1": "K",
                "c1": "B",
                "e8": "k",
            ])
        )
        #expect(game.status == .drawByInsufficientMaterial)
    }

    @Test func kingAndKnightVersusKingIsInsufficientMaterial() {
        let game = ChessGame(
            state: TestPosition.state([
                "e1": "K",
                "b1": "N",
                "e8": "k",
            ])
        )
        #expect(game.status == .drawByInsufficientMaterial)
    }

    @Test func sameColorBishopsAreInsufficientMaterial() {
        let game = ChessGame(
            state: TestPosition.state([
                "e1": "K",
                "c1": "B",
                "e8": "k",
                "f8": "b",
            ])
        )
        #expect(game.status == .drawByInsufficientMaterial)
    }

    @Test func oppositeColorBishopsAreNotInsufficientMaterial() {
        let state = TestPosition.state([
            "e1": "K",
            "c1": "B",
            "e8": "k",
            "a8": "b",
        ])
        #expect(engine.isInsufficientMaterial(in: state) == false)
        #expect(ChessGame(state: state).status == .active)
    }

    @Test func kingKnightVersusKingBishopIsNotInsufficientMaterial() {
        let state = TestPosition.state([
            "e1": "K",
            "b1": "N",
            "e8": "k",
            "c8": "b",
        ])
        #expect(engine.isInsufficientMaterial(in: state) == false)
    }

    @Test func twoKnightsVersusKingIsNotInsufficientMaterial() {
        let state = TestPosition.state([
            "e1": "K",
            "b1": "N",
            "g1": "N",
            "e8": "k",
        ])
        #expect(engine.isInsufficientMaterial(in: state) == false)
    }

    @Test func resignationEndsTheGame() {
        var game = ChessGame()
        game.resign(by: .white)
        #expect(game.status == .resigned(loser: .white))
        #expect(game.status.winner == .black)
        #expect(game.status.displayText(sideToMove: .white) == "White resigned. Black wins.")
        game.play("e2", "e4")
        #expect(game.state.board.piece(at: TestPosition.square("e2"))?.type == .pawn)
    }

    @Test func drawAgreementEndsTheGame() {
        var game = ChessGame()
        game.offerDraw(from: .white)
        #expect(game.pendingDrawOfferFrom == .white)
        game.acceptDraw()
        #expect(game.status == .drawByAgreement)
        #expect(game.status.displayText(sideToMove: .white) == "Draw agreed.")
    }

    @Test func decliningADrawLeavesTheGameActive() {
        var game = ChessGame()
        game.offerDraw(from: .white)
        game.declineDraw()
        #expect(game.pendingDrawOfferFrom == nil)
        #expect(game.status == .active)
        game.play("e2", "e4")
        #expect(game.currentTurn == .black)
    }

    @Test func takeBackRestoresThePreviousPosition() {
        var game = ChessGame()
        game.play("e2", "e4")
        game.play("e7", "e5")

        game.takeBack(plies: 1)

        #expect(game.playedMoves.map(\.san) == ["e4"])
        #expect(game.currentTurn == .black)
        #expect(game.state.board.piece(at: TestPosition.square("e5")) == nil)
        #expect(game.state.board.piece(at: TestPosition.square("e4"))?.type == .pawn)
        #expect(game.isActive)
    }

    @Test func takeBackToTheOpeningClearsTheRecord() {
        var game = ChessGame()
        game.play("e2", "e4")
        game.takeBack(plies: 1)

        #expect(game.playedMoves.isEmpty)
        #expect(game.currentTurn == .white)
        #expect(game.state.castlingRights == .all)
        #expect(game.state.board.piece(at: TestPosition.square("e2"))?.type == .pawn)
    }

    @Test func resetRestoresAStandardGame() {
        var game = ChessGame()
        game.play("e2", "e4")
        game.resign(by: .black)
        game.reset()

        #expect(game.state.sideToMove == .white)
        #expect(game.state.castlingRights == .all)
        #expect(game.state.enPassantSquare == nil)
        #expect(game.state.halfmoveClock == 0)
        #expect(game.state.fullmoveNumber == 1)
        #expect(game.playedMoves.isEmpty)
        #expect(game.positionHistory.count == 1)
        #expect(game.pendingDrawOfferFrom == nil)
        #expect(game.status == .active)
        #expect(game.state.board.piece(at: TestPosition.square("e2"))?.type == .pawn)
    }
}
