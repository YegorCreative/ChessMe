import Foundation
import Testing
@testable import ChessMe

@MainActor
private final class PlaybackTime {
    var value: TimeInterval = 100
}

@MainActor
struct MovePlaybackTests {
    private func p(_ value: String) -> ChessPosition { TestPosition.square(value) }

    private func play(_ vm: GameViewModel, _ from: String, _ to: String) {
        #expect(vm.attemptMove(from: p(from), to: p(to)) == .moved)
    }

    private func opening() -> GameViewModel {
        var config = PlayConfiguration.passAndPlay
        config.orientation = .whiteFixed
        let vm = GameViewModel(configuration: config)
        play(vm, "e2", "e4")
        play(vm, "d7", "d5")
        play(vm, "e4", "d5")
        return vm
    }

    private func defaults() -> UserDefaults {
        UserDefaults(suiteName: "MovePlaybackTests." + UUID().uuidString)!
    }

    @Test func navigationShowsHistoricalPositionsAndPreservesLiveGame() {
        let vm = opening()
        let live = vm.game
        vm.selectIfOwnPiece(at: p("d8"))
        #expect(vm.selectedPosition == p("d8"))

        vm.reviewStart()
        #expect(vm.isReviewing)
        #expect(vm.reviewPly == 0)
        #expect(vm.placedPieces.count == 32)
        #expect(vm.boardState.piece(at: p("e2"))?.type == .pawn)
        #expect(vm.selectedPosition == nil)
        #expect(vm.lastMove == nil)
        #expect(vm.reviewTitle == "Reviewing move 0")

        vm.reviewBack()
        #expect(vm.reviewPly == 0)
        vm.reviewForward()
        vm.reviewForward()
        #expect(vm.reviewPly == 2)
        #expect(vm.boardState.piece(at: p("d5"))?.color == .black)

        vm.reviewEnd()
        #expect(vm.reviewPly == 3)
        #expect(vm.placedPieces.count == 31)
        vm.reviewForward()
        #expect(vm.reviewPly == 3)
        vm.review(at: -1)
        vm.review(at: 4)
        #expect(vm.reviewPly == 3)

        #expect(vm.game == live)
        vm.returnToLive()
        #expect(!vm.isReviewing)
        #expect(vm.game == live)
        #expect(vm.canInteractWithBoard)
    }

    @Test func reviewBlocksMovesAndGameChanges() {
        let vm = opening()
        let live = vm.game
        vm.reviewStart()
        #expect(!vm.canInteractWithBoard)
        #expect(vm.handleTap(at: p("e2")) == .ignored)
        vm.selectIfOwnPiece(at: p("d8"))
        #expect(vm.selectedPosition == nil)
        #expect(vm.attemptMove(from: p("d8"), to: p("d5")) == .ignored)
        #expect(!vm.canUndo)
        vm.undo()
        vm.resign()
        vm.offerDraw()
        #expect(vm.game == live)
        #expect(vm.selectedLegalMoves.isEmpty)
        #expect(vm.displaySquares.allSatisfy { !$0.isLegalDestination && !$0.isSelected && !$0.isLastMove })

        vm.returnToLive()
        play(vm, "d8", "d5")
        #expect(vm.game.playedMoves.count == 4)
    }

    @Test func clockContinuesAndTimeoutDoesNotLeaveReview() {
        let time = PlaybackTime()
        var config = PlayConfiguration.passAndPlay
        config.timeControl = TimeControl(minutes: 1)
        let vm = GameViewModel(configuration: config, now: { time.value })
        vm.activateClock(automatic: false)
        play(vm, "e2", "e4")
        vm.reviewStart()
        #expect(vm.isClockRunning)
        time.value += 10
        vm.updateClock()
        #expect(vm.clock?.black == 50)
        #expect(vm.clock?.white == 60)
        #expect(!vm.isClockPaused)

        vm.reviewEnd()
        time.value += 5
        vm.updateClock()
        #expect(vm.clock?.black == 45)
        vm.reviewStart()
        time.value += 45
        vm.updateClock()
        #expect(vm.game.status == .timeout(loser: .black))
        #expect(vm.isReviewing)
        #expect(vm.reviewPly == 0)
        vm.returnToLive()
        #expect(vm.isGameOver)
        #expect(!vm.canInteractWithBoard)
        vm.suspendClock()
    }

    @Test func specialMovesAreReplayed() {
        var config = PlayConfiguration.passAndPlay
        config.orientation = .whiteFixed
        let castleState = TestPosition.state(
            ["e1": "K", "h1": "R", "a8": "k", "h7": "p"], castlingRights: [.all]
        )
        let vm = GameViewModel(game: ChessGame(state: castleState), configuration: config)
        play(vm, "e1", "g1")
        play(vm, "h7", "h6")
        vm.reviewStart()
        #expect(vm.boardState.piece(at: p("h1"))?.type == .rook)
        vm.reviewForward()
        #expect(vm.boardState.piece(at: p("g1"))?.type == .king)
        #expect(vm.boardState.piece(at: p("f1"))?.type == .rook)
        #expect(vm.boardState.piece(at: p("e1")) == nil)

        var promotion = ChessGame(state: TestPosition.state(
            ["e1": "K", "e8": "k", "a7": "P"]
        ))
        promotion.play("a7", "a8", promotion: .queen)
        let promoted = GameViewModel(game: promotion, configuration: config)
        promoted.reviewStart()
        #expect(promoted.boardState.piece(at: p("a7"))?.type == .pawn)
        promoted.reviewEnd()
        #expect(promoted.boardState.piece(at: p("a8"))?.type == .queen)

        var passant = ChessGame()
        passant.play("e2", "e4")
        passant.play("a7", "a6")
        passant.play("e4", "e5")
        passant.play("d7", "d5")
        passant.play("e5", "d6")
        let ep = GameViewModel(game: passant, configuration: config)
        ep.review(at: 4)
        #expect(ep.boardState.piece(at: p("d5"))?.color == .black)
        ep.review(at: 5)
        #expect(ep.boardState.piece(at: p("d5")) == nil)
        #expect(ep.boardState.piece(at: p("d6"))?.color == .white)
    }

    @Test func savedAndResumedGamesCanBeReviewed() throws {
        for finished in [false, true] {
            let local = defaults()
            let store = SavedGamesStore(defaults: local)
            let preferences = AppPreferences(defaults: defaults())
            let vm = GameViewModel(game: ChessGame(), configuration: {
                var c = PlayConfiguration.passAndPlay
                c.orientation = .whiteFixed
                return c
            }())
            vm.attachPersistence(store: store, preferences: preferences, restoring: false)
            play(vm, "e2", "e4")
            play(vm, "e7", "e5")
            if finished { vm.resign() }
            let savedBefore = try #require(store.games.first)
            vm.review(at: 1)
            #expect(store.games.first == savedBefore)
            vm.saveCurrentGame()
            vm.suspendClock()

            let reloaded = SavedGamesStore(defaults: local)
            let saved = try #require(reloaded.games.first)
            let restored = try #require(saved.restoredGame())
            let resumed = GameViewModel(game: restored, configuration: try #require(saved.configuration))
            resumed.restoreClock(saved.clock, gameID: saved.id)
            resumed.attachPersistence(store: reloaded, preferences: preferences, restoring: true)
            resumed.reviewStart()
            #expect(resumed.boardState.piece(at: p("e2"))?.type == .pawn)
            resumed.review(at: 1)
            #expect(resumed.boardState.piece(at: p("e7"))?.type == .pawn)
            #expect(resumed.reviewTitle == "Reviewing move 1")
            resumed.reviewEnd()
            #expect(resumed.boardState.piece(at: p("e5"))?.color == .black)
            #expect(resumed.game.isActive == !finished)
            resumed.returnToLive()
            #expect(ChessFEN.encode(resumed.game.state) == saved.fen)
            if !finished {
                play(resumed, "g1", "f3")
                #expect(reloaded.games.first?.moves == ["e2e4", "e7e5", "g1f3"])
            }
            resumed.suspendClock()
        }
    }

    @Test func checkmateCanBeReviewedAndNewGameExitsReview() throws {
        let demo = try #require(SavedGame.demo(finished: true, timed: false))
        let game = try #require(demo.restoredGame())
        let vm = GameViewModel(game: game, configuration: try #require(demo.configuration))
        vm.reviewEnd()
        #expect(vm.checkedKingPosition == p("e8"))
        #expect(vm.reviewTitle == "Reviewing move 4")
        vm.reviewBack()
        #expect(vm.checkedKingPosition == nil)
        #expect(vm.boardState.piece(at: p("f7"))?.color == .black)
        vm.startNewGame()
        #expect(!vm.isReviewing)
        vm.reviewStart()
        #expect(!vm.isReviewing)
        #expect(vm.canInteractWithBoard)
    }

    @Test func pendingPromotionPreventsReviewAndFlippingKeepsPosition() {
        let state = TestPosition.state(["e1": "K", "h8": "k", "a7": "P", "g7": "p"])
        var config = PlayConfiguration.passAndPlay
        config.orientation = .whiteFixed
        var game = ChessGame(state: state)
        game.play("e1", "d1")
        game.play("g7", "g6")
        let vm = GameViewModel(game: game, configuration: config)
        vm.review(at: 1)
        vm.flipBoard()
        #expect(vm.boardOrientation == .blackAtBottom)
        #expect(vm.reviewPly == 1)
        vm.returnToLive()

        vm.reviewEnd()
        vm.returnToLive()
        #expect(vm.attemptMove(from: p("a7"), to: p("a8")) == .promotionPending)
        vm.reviewStart()
        #expect(!vm.isReviewing)
        vm.choosePromotion(.queen)
        #expect(vm.game.playedMoves.count == 3)
    }

    @Test func remoteUpdateKeepsCompatibleReviewPosition() throws {
        let vm = opening()
        let live = vm.game
        vm.review(at: 1)
        vm.replaceWithRemoteGame(live, clock: nil, orientation: .whiteFixed, flipped: false)
        #expect(vm.reviewPly == 1)
        #expect(vm.boardState.piece(at: p("e4"))?.type == .pawn)

        var other = ChessGame()
        other.play("d2", "d4")
        vm.replaceWithRemoteGame(other, clock: nil, orientation: .whiteFixed, flipped: false)
        #expect(!vm.isReviewing)
    }

    @Test func coordinatesDefaultOnUnlessUserChangedSetting() {
        let fresh = defaults()
        #expect(AppPreferences(defaults: fresh).showCoordinates)

        let existing = defaults()
        existing.set("sculptural", forKey: "chess.pieceTheme")
        let preferences = AppPreferences(defaults: existing)
        #expect(preferences.showCoordinates)
        preferences.showCoordinates = false
        #expect(!AppPreferences(defaults: existing).showCoordinates)
        preferences.showCoordinates = true
        #expect(AppPreferences(defaults: existing).showCoordinates)
    }
}
