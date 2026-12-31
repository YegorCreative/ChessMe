import Testing
@testable import ChessMe

@MainActor
struct ComputerPlayerTests {
    @Test func computerPlayIsReady() {
        #expect(ComputerPlayAvailability.isPlayable)
        let opponent = ComputerOpponent(strength: .casual)
        #expect(opponent.isReady)
        #expect(opponent.participant == .computer)
    }

    @Test func computerPlaysALegalOpeningMove() async {
        let opponent = ComputerOpponent(strength: .learning)
        let engine = ChessEngine()
        let move = await opponent.chooseMove(in: .standard, using: engine)

        let legal = engine.legalMoves(in: .standard)
        #expect(move != nil)
        #expect(legal.contains(move!))
    }

    @Test func computerTakesAHangingQueen() async {
        let state = TestPosition.state(
            [
                "e1": "K",
                "a4": "Q",
                "e8": "k",
                "a8": "q",
            ],
            sideToMove: .black
        )
        let opponent = ComputerOpponent(strength: .expert)
        let move = await opponent.chooseMove(in: state, using: ChessEngine())

        #expect(move?.uci == "a8a4")
    }

    @Test func computerFindsMateInOne() async {
        let state = TestPosition.state(
            [
                "c6": "K",
                "b6": "Q",
                "a8": "k",
            ],
            sideToMove: .white
        )
        let opponent = ComputerOpponent(strength: .expert)
        let move = await opponent.chooseMove(in: state, using: ChessEngine())

        #expect(move?.uci == "b6b7")
    }

    @Test func computerAnswersAfterTheHumanMoves() async {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .white, strength: .learning))

        #expect(viewModel.computerIsReady)
        #expect(viewModel.configuration.participant(for: .black) == .computer)

        let result = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        #expect(result == .moved)

        let answered = await waitUntil(timeout: .seconds(3)) {
            viewModel.game.playedMoves.count == 2 && !viewModel.isComputerThinking
        }

        #expect(answered)
        #expect(viewModel.game.currentTurn == .white)
        #expect(viewModel.canInteractWithBoard)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e4"))?.type == .pawn)
    }

    @Test func resigningAgainstTheComputerLosesForTheHuman() {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .black, strength: .casual))
        viewModel.resign()
        #expect(viewModel.game.status == .resigned(loser: .black))
    }

    @Test func computerDeclinesADrawFromALevelPosition() async {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .white, strength: .casual))
        viewModel.offerDraw()
        #expect(viewModel.drawOfferFrom == .white)

        let settled = await waitUntil(timeout: .seconds(2)) {
            viewModel.drawOfferFrom == nil && viewModel.game.isActive
        }
        #expect(settled)
    }

    private func waitUntil(timeout: Duration, condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now.advanced(by: timeout)
        while ContinuousClock.now < deadline {
            if condition() {
                return true
            }
            try? await Task.sleep(for: .milliseconds(40))
        }
        return condition()
    }
}
