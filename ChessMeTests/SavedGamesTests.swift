import Foundation
import Testing
@testable import ChessMe

@MainActor
private final class SharedSavedGamesCloud: SavedGamesCloudStoring {
    var data: Data?
    var onSavedGamesChange: (() -> Void)?
    func loadSavedGames() -> Data? { data }
    func storeSavedGames(_ data: Data) { self.data = data }
}

@MainActor
private final class SavedGamesTime {
    var value: TimeInterval = 1_000
}

@MainActor
struct SavedGamesTests {
    private func defaults() -> UserDefaults {
        UserDefaults(suiteName: "SavedGamesTests.\(UUID().uuidString)")!
    }

    private func move(_ vm: GameViewModel, _ from: String, _ to: String) {
        #expect(vm.attemptMove(from: TestPosition.square(from), to: TestPosition.square(to)) == .moved)
    }

    @Test func everyMoveSavesAndReloadsWithAllSettings() throws {
        let local = defaults()
        let cloud = SharedSavedGamesCloud()
        let store = SavedGamesStore(defaults: local, cloud: cloud)
        let preferences = AppPreferences(defaults: defaults())
        preferences.pieceTheme = .toyFriends

        var configuration = PlayConfiguration.vsComputer(humanColor: .black, strength: .expert)
        configuration.timeControl = TimeControl(minutes: 10, increment: 3)
        let state = TestPosition.state(["e1": "K", "d1": "R", "e8": "k", "a7": "p"], sideToMove: .black)
        let vm = GameViewModel(game: ChessGame(state: state), configuration: configuration)
        vm.attachPersistence(store: store, preferences: preferences, restoring: false)

        move(vm, "a7", "a6")
        #expect(store.games.count == 1)
        #expect(store.games.first?.moves == ["a7a6"])

        vm.setOrientation(.whiteFixed)
        preferences.pieceTheme = .sculptural
        vm.saveCurrentGame()

        let reloaded = SavedGamesStore(defaults: local, cloud: cloud)
        let saved = try #require(reloaded.latestActive)
        let restored = try #require(saved.restoredGame())
        #expect(ChessFEN.encode(restored.state) == saved.fen)
        #expect(saved.initialFEN == ChessFEN.encode(state))
        #expect(restored.playedMoves.map(\.move.uci) == ["a7a6"])
        var expectedConfiguration = configuration
        expectedConfiguration.orientation = .whiteFixed
        #expect(saved.configuration == expectedConfiguration)
        #expect(saved.configuration?.computerStrength == .expert)
        #expect(saved.orientation == BoardOrientationPreference.whiteFixed.rawValue)
        #expect(saved.pieceTheme == "sculptural")
        #expect(saved.clock == vm.clock)
        #expect(cloud.data != nil)
    }

    @Test func undoAndFinishedGamesPersist() throws {
        let store = SavedGamesStore(defaults: defaults())
        let preferences = AppPreferences(defaults: defaults())
        let vm = GameViewModel()
        vm.attachPersistence(store: store, preferences: preferences, restoring: false)

        move(vm, "e2", "e4")
        move(vm, "d7", "d5")
        vm.undo()
        #expect(store.latestActive?.moves == ["e2e4"])

        vm.resign()
        #expect(store.latestActive == nil)
        let finished = try #require(store.games.first)
        #expect(finished.restoredGame()?.status == .resigned(loser: .black))

        vm.startNewGame()
        #expect(vm.savedGameID != finished.id)
        move(vm, "d2", "d4")
        #expect(store.games.count == 2)
        #expect(store.latestActive?.moves == ["d2d4"])
    }

    @Test func newerCloudOrLocalWriteWins() throws {
        let cloud = SharedSavedGamesCloud()
        let time = SavedGamesTime()
        let phone = SavedGamesStore(defaults: defaults(), cloud: cloud, now: { time.value })
        var first = makeGame(id: UUID())
        first.pieceTheme = "classic"
        phone.save(first)

        let tablet = SavedGamesStore(defaults: defaults(), cloud: cloud, now: { time.value })
        #expect(tablet.games == phone.games)

        var old = try #require(phone.games.first)
        time.value += 10
        var newer = old
        newer.pieceTheme = "ceramic"
        tablet.save(newer)

        phone.synchronize()
        #expect(phone.games.first?.pieceTheme == "ceramic")

        old.updatedAt = 1
        let merged = SavedGamesStore.merge([old], tablet.games)
        #expect(merged.first?.pieceTheme == "ceramic")
        #expect(SavedGamesStore.merge(tablet.games, [old]) == merged)
    }

    @Test func remoteUpdateChangesOpenGameWithoutOverwritingCloud() throws {
        let cloud = SharedSavedGamesCloud()
        let time = SavedGamesTime()
        let phone = SavedGamesStore(defaults: defaults(), cloud: cloud, now: { time.value })
        let preferences = AppPreferences(defaults: defaults())
        let vm = GameViewModel()
        vm.attachPersistence(store: phone, preferences: preferences, restoring: false)
        move(vm, "e2", "e4")

        var remote = try #require(phone.games.first)
        var game = try #require(remote.restoredGame())
        let e5 = try #require(ChessEngine().legalMoves(in: game.state).first { $0.uci == "e7e5" })
        game.play(e5)
        remote.moves.append("e7e5")
        remote.fen = ChessFEN.encode(game.state)
        time.value += 5
        let other = SavedGamesStore(defaults: defaults(), cloud: cloud, now: { time.value })
        other.save(remote)
        let before = cloud.data

        phone.synchronize()
        #expect(vm.game.playedMoves.map { $0.move.uci } == ["e2e4", "e7e5"])
        #expect(cloud.data == before)
    }

    @Test func retainsOnlyRecentGamesWellBelowCloudLimit() {
        let cloud = SharedSavedGamesCloud()
        let time = SavedGamesTime()
        let store = SavedGamesStore(defaults: defaults(), cloud: cloud, now: { time.value })
        var ids: [UUID] = []
        for _ in 0..<8 {
            time.value += 1
            let game = makeGame(id: UUID())
            ids.append(game.id)
            store.save(game)
        }
        #expect(store.games.count == SavedGamesStore.maximumGames)
        #expect(Set(store.games.map(\.id)) == Set(ids.suffix(5)))
        #expect((cloud.data?.count ?? Int.max) <= SavedGamesStore.maximumBytes)
    }

    @Test func restoresClockAndCustomPositionFEN() throws {
        let state = TestPosition.state(
            ["e1": "K", "h1": "R", "e8": "k", "a8": "r"],
            sideToMove: .black,
            castlingRights: .all,
            halfmoveClock: 7,
            fullmoveNumber: 22
        )
        let fen = ChessFEN.encode(state)
        #expect(fen == "r3k3/8/8/8/8/8/8/4K2R b KQkq - 7 22")
        let decoded = try #require(ChessFEN.decode(fen))
        #expect(ChessFEN.encode(decoded) == fen)

        var saved = makeGame(id: UUID())
        let control = TimeControl(minutes: 5)
        var clock = ChessClock(control: control, active: .white)
        clock.advance(by: 42)
        saved.timeControl = control
        saved.clock = clock
        let data = try JSONEncoder().encode(saved)
        let restored = try JSONDecoder().decode(SavedGame.self, from: data)
        #expect(restored.clock?.white == 258)
        #expect(restored.restoredGame() != nil)

        saved.moves = ["e2e5"]
        #expect(saved.restoredGame() == nil)
        #expect(ChessFEN.decode("not a position") == nil)
    }

    private func makeGame(id: UUID) -> SavedGame {
        let fen = ChessFEN.encode(.standard)
        return SavedGame(
            id: id,
            initialFEN: fen,
            fen: fen,
            moves: [],
            mode: "passAndPlay",
            computerStrength: "casual",
            humanColor: .white,
            orientation: "whiteFixed",
            boardFlipped: false,
            timeControl: nil,
            clock: nil,
            pieceTheme: "classic",
            boardTheme: "classic",
            status: .active,
            pendingDrawOffer: nil,
            updatedAt: 0
        )
    }
}
