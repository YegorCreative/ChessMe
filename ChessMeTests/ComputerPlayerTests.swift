import Testing
@testable import ChessMe

@MainActor
struct ComputerPlayerTests {
    @Test func computerPlayIsNotClaimedUntilStockfishIsReady() {
        #expect(ComputerPlayAvailability.isPlayable == false)
        let opponent = ComputerOpponent(strength: .casual)
        #expect(opponent.isReady == false)
        #expect(opponent.participant == .computer)
    }

    @Test func computerOpponentDoesNotInventAMove() async {
        let opponent = ComputerOpponent(strength: .expert)
        let move = await opponent.chooseMove(in: .standard, using: ChessEngine())
        #expect(move == nil)
    }

    @Test func vsComputerSessionDoesNotMoveForTheEngineWhenItIsUnready() {
        let viewModel = GameViewModel(configuration: .vsComputer(humanColor: .white, strength: .casual))

        #expect(viewModel.configuration.participant(for: .black) == .computer)
        #expect(viewModel.computerIsReady == false)

        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        viewModel.beginIfNeeded()

        #expect(viewModel.game.currentTurn == .black)
        #expect(viewModel.isComputerTurn)
        #expect(!viewModel.isComputerThinking)
        #expect(!viewModel.canInteractWithBoard)
        #expect(viewModel.game.playedMoves.count == 1)
        #expect(viewModel.boardState.piece(at: TestPosition.square("e7"))?.type == .pawn)
    }
}
