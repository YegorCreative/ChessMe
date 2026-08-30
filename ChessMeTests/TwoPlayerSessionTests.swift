import Testing
@testable import ChessMe

@MainActor
struct TwoPlayerSessionTests {
    @Test func localTwoPlayerSessionPlaysBothColorsOnOneDevice() {
        let viewModel = GameViewModel(configuration: .passAndPlay)

        #expect(viewModel.configuration.isLocalTwoPlayer)
        #expect(viewModel.isHumanTurn)

        let whiteMove = viewModel.attemptMove(
            from: TestPosition.square("e2"),
            to: TestPosition.square("e4")
        )
        #expect(whiteMove == .moved)
        #expect(viewModel.game.currentTurn == .black)
        #expect(viewModel.isHumanTurn)

        let blackMove = viewModel.attemptMove(
            from: TestPosition.square("e7"),
            to: TestPosition.square("e5")
        )
        #expect(blackMove == .moved)
        #expect(viewModel.game.currentTurn == .white)
        #expect(viewModel.game.playedMoves.count == 2)
    }

    @Test func passAndPlayFlipsWithTheSideToMoveByDefault() {
        let viewModel = GameViewModel(configuration: .passAndPlay)

        #expect(viewModel.orientationPreference == .flipEachTurn)
        #expect(viewModel.boardOrientation == .whiteAtBottom)

        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        #expect(viewModel.boardOrientation == .blackAtBottom)

        _ = viewModel.attemptMove(from: TestPosition.square("e7"), to: TestPosition.square("e5"))
        #expect(viewModel.boardOrientation == .whiteAtBottom)
    }

    @Test func whiteFixedOrientationDoesNotRotateAfterAMove() {
        var configuration = PlayConfiguration.passAndPlay
        configuration.orientation = .whiteFixed
        let viewModel = GameViewModel(configuration: configuration)

        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))

        #expect(viewModel.orientationPreference == .whiteFixed)
        #expect(viewModel.boardOrientation == .whiteAtBottom)
    }

    @Test func blackFixedKeepsBlackAtTheBottom() {
        var configuration = PlayConfiguration.passAndPlay
        configuration.orientation = .blackFixed
        let viewModel = GameViewModel(configuration: configuration)

        #expect(viewModel.boardOrientation == .blackAtBottom)
        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        #expect(viewModel.boardOrientation == .blackAtBottom)
    }

    @Test func changingOrientationPreferenceUpdatesTheBoard() {
        let viewModel = GameViewModel(configuration: .passAndPlay)
        viewModel.setOrientation(.whiteFixed)
        #expect(viewModel.boardOrientation == .whiteAtBottom)

        viewModel.setOrientation(.blackFixed)
        #expect(viewModel.boardOrientation == .blackAtBottom)
    }

    @Test func tableModeNeverRotatesTheBoard() {
        let viewModel = GameViewModel(configuration: .table)
        #expect(viewModel.boardOrientation == .whiteAtBottom)

        _ = viewModel.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4"))
        #expect(viewModel.boardOrientation == .whiteAtBottom)

        viewModel.setOrientation(.flipEachTurn)
        #expect(viewModel.boardOrientation == .whiteAtBottom)
    }
}
