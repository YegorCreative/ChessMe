import Testing
@testable import ChessMe

@MainActor
struct GameViewModelTests {
    @Test func ordinaryTapMovePlaysThroughTheEngine() {
        let viewModel = GameViewModel()

        viewModel.toggleSelection(at: TestPosition.square("e2"))
        viewModel.toggleSelection(at: TestPosition.square("e4"))

        #expect(viewModel.boardState.piece(at: TestPosition.square("e2")) == nil)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e4"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e4"))?.color == .white)
        #expect(viewModel.game.currentTurn == .black)
        #expect(viewModel.selectedPosition == nil)
    }

    @Test func illegalMoveIsRejectedAndSelectionRemains() {
        let viewModel = GameViewModel()

        viewModel.toggleSelection(at: TestPosition.square("e2"))
        viewModel.toggleSelection(at: TestPosition.square("e5"))

        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e5")) == nil)
        #expect(viewModel.selectedPosition == TestPosition.square("e2"))
        #expect(viewModel.game.currentTurn == .white)
    }

    @Test func selectingAnotherFriendlyPieceSwitchesSelection() {
        let viewModel = GameViewModel()

        viewModel.toggleSelection(at: TestPosition.square("e2"))
        #expect(viewModel.selectedPosition == TestPosition.square("e2"))

        viewModel.toggleSelection(at: TestPosition.square("d2"))
        #expect(viewModel.selectedPosition == TestPosition.square("d2"))
        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("d2"))?.type == .pawn)
    }

    @Test func selfCheckMoveIsRejected() {
        let game = ChessGame(
            state: TestPosition.state([
                "e1": "K",
                "e2": "B",
                "e8": "r",
            ])
        )
        let viewModel = GameViewModel(game: game)

        viewModel.toggleSelection(at: TestPosition.square("e2"))
        viewModel.toggleSelection(at: TestPosition.square("d3"))

        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .bishop)
        #expect(viewModel.boardState.piece(at: TestPosition.square("d3")) == nil)
        #expect(viewModel.game.currentTurn == .white)
    }

    @Test func promotionWaitsForAChoiceThenAppliesTheExactMove() {
        let game = ChessGame(
            state: TestPosition.state([
                "a7": "P",
                "e1": "K",
                "e8": "k",
            ])
        )
        let viewModel = GameViewModel(game: game)

        viewModel.toggleSelection(at: TestPosition.square("a7"))
        viewModel.toggleSelection(at: TestPosition.square("a8"))

        #expect(viewModel.pendingPromotion != nil)
        #expect(viewModel.pendingPromotion?.options.count == 4)
        #expect(viewModel.boardState.piece(at: TestPosition.square("a7"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("a8")) == nil)

        viewModel.choosePromotion(.rook)

        #expect(viewModel.pendingPromotion == nil)
        #expect(viewModel.boardState.piece(at: TestPosition.square("a7")) == nil)
        #expect(viewModel.boardState.piece(at: TestPosition.square("a8"))?.type == .rook)
        #expect(viewModel.boardState.piece(at: TestPosition.square("a8"))?.color == .white)
        #expect(viewModel.game.playedMoves.last?.move.promotion == .rook)
    }

    @Test func checkmatePreventsFurtherMoves() {
        let viewModel = GameViewModel()
        playFoolMate(on: viewModel)

        #expect(viewModel.isGameOver)
        #expect(viewModel.game.status == .checkmate(winner: .black))

        viewModel.toggleSelection(at: TestPosition.square("e2"))
        viewModel.toggleSelection(at: TestPosition.square("e4"))

        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e4")) == nil)
        #expect(viewModel.game.currentTurn == .white)
    }

    @Test func startNewGameRestoresTheStartingPosition() {
        let viewModel = GameViewModel()
        viewModel.toggleSelection(at: TestPosition.square("e2"))
        viewModel.toggleSelection(at: TestPosition.square("e4"))
        viewModel.offerDraw()

        viewModel.startNewGame()

        #expect(viewModel.game.currentTurn == .white)
        #expect(viewModel.game.status == .active)
        #expect(viewModel.selectedPosition == nil)
        #expect(viewModel.pendingPromotion == nil)
        #expect(viewModel.drawOfferFrom == nil)
        #expect(viewModel.game.playedMoves.isEmpty)
        #expect(viewModel.game.positionHistory.count == 1)
        #expect(viewModel.game.state.castlingRights == .all)
        #expect(viewModel.game.state.enPassantSquare == nil)
        #expect(viewModel.game.state.halfmoveClock == 0)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e4")) == nil)
    }

    @Test func resignEndsTheGameForTheSideToMove() {
        let viewModel = GameViewModel()
        viewModel.resign()

        #expect(viewModel.game.status == .resigned(loser: .white))
        #expect(viewModel.isGameOver)
        viewModel.toggleSelection(at: TestPosition.square("e2"))
        #expect(viewModel.selectedPosition == nil)
    }

    @Test func selectedPieceExposesEngineLegalDestinations() {
        let viewModel = GameViewModel()
        viewModel.toggleSelection(at: TestPosition.square("e2"))

        let destinations = Set(viewModel.selectedLegalMoves.map(\.to.algebraic))
        #expect(destinations == ["e3", "e4"])
        #expect(viewModel.displaySquares.contains { $0.position.algebraic == "e4" && $0.isLegalDestination })
        #expect(viewModel.displaySquares.contains { $0.position.algebraic == "e2" && $0.isSelected })
    }

    @Test func attemptMoveUsesEngineAndRecordsLastMove() {
        let viewModel = GameViewModel()
        let result = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))

        #expect(result == .moved)
        #expect(viewModel.lastMove?.from.algebraic == "e2")
        #expect(viewModel.lastMove?.to.algebraic == "e4")
        #expect(viewModel.displaySquares.contains { $0.position.algebraic == "e2" && $0.isLastMove })
        #expect(viewModel.displaySquares.contains { $0.position.algebraic == "e4" && $0.isLastMove })
    }

    @Test func illegalAttemptMoveDoesNotChangeThePosition() {
        let viewModel = GameViewModel()
        viewModel.selectIfOwnPiece(at: TestPosition.square("e2"))
        let result = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e5"))

        #expect(result == .illegal)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.selectedPosition == TestPosition.square("e2"))
    }

    @Test func drawOfferCanBeAcceptedOrDeclined() {
        let viewModel = GameViewModel()
        viewModel.offerDraw()
        #expect(viewModel.drawOfferFrom == .white)

        viewModel.declineDraw()
        #expect(viewModel.drawOfferFrom == nil)
        #expect(viewModel.game.status == .active)

        viewModel.offerDraw()
        viewModel.acceptDraw()
        #expect(viewModel.game.status == .drawByAgreement)
    }

    @Test func undoRestoresThePreviousPly() {
        let viewModel = GameViewModel()
        #expect(!viewModel.canUndo)

        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        _ = viewModel.attemptMove(from: TestPosition.square("e7"), to: TestPosition.square("e5"))
        #expect(viewModel.canUndo)

        viewModel.undo()

        #expect(viewModel.game.playedMoves.count == 1)
        #expect(viewModel.game.currentTurn == .black)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e5")) == nil)
        #expect(viewModel.canInteractWithBoard)
    }

    @Test func undoAgainstTheComputerRemovesTheReplyAsWell() async {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .white, strength: .learning))
        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))

        let answered = await waitUntil {
            viewModel.game.playedMoves.count == 2 && !viewModel.isComputerThinking
        }
        #expect(answered)

        viewModel.undo()

        #expect(viewModel.game.playedMoves.isEmpty)
        #expect(viewModel.game.currentTurn == .white)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(viewModel.canInteractWithBoard)
    }

    @Test func undoCancelsAComputerReplyThatHasNotLanded() async {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .white, strength: .learning))
        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        viewModel.undo()

        try? await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.game.playedMoves.isEmpty)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e2"))?.type == .pawn)
        #expect(!viewModel.isComputerThinking)
    }

    private func waitUntil(timeout: Duration = .seconds(3), condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now.advanced(by: timeout)
        while ContinuousClock.now < deadline {
            if condition() {
                return true
            }
            try? await Task.sleep(for: .milliseconds(40))
        }
        return condition()
    }

    private func playFoolMate(on viewModel: GameViewModel) {
        let taps = ["f2", "f3", "e7", "e5", "g2", "g4", "d8", "h4"]
        for square in taps {
            viewModel.toggleSelection(at: TestPosition.square(square))
        }
    }
}
