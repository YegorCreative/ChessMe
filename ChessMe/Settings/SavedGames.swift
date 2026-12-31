import Foundation
import Combine
import SwiftUI

nonisolated enum ChessFEN {
    private static let letters: [ChessPieceType: String] = [
        .king: "k", .queen: "q", .rook: "r", .bishop: "b", .knight: "n", .pawn: "p"
    ]

    static func encode(_ state: GameState) -> String {
        var rows: [String] = []
        for rank in stride(from: 7, through: 0, by: -1) {
            var row = ""
            var empty = 0
            for file in 0..<8 {
                if let piece = state.board.piece(at: ChessPosition(file: file, rank: rank)) {
                    if empty > 0 {
                        row += String(empty)
                        empty = 0
                    }
                    let letter = letters[piece.type] ?? ""
                    row += piece.color == .white ? letter.uppercased() : letter
                } else {
                    empty += 1
                }
            }
            if empty > 0 { row += String(empty) }
            rows.append(row)
        }

        var castling = ""
        if state.castlingRights.contains(.whiteKingside) { castling += "K" }
        if state.castlingRights.contains(.whiteQueenside) { castling += "Q" }
        if state.castlingRights.contains(.blackKingside) { castling += "k" }
        if state.castlingRights.contains(.blackQueenside) { castling += "q" }
        if castling.isEmpty { castling = "-" }

        let enPassant = state.enPassantSquare.flatMap { $0.isWithinBoard ? $0.algebraic : nil } ?? "-"
        return [
            rows.joined(separator: "/"),
            state.sideToMove == .white ? "w" : "b",
            castling,
            enPassant,
            String(state.halfmoveClock),
            String(state.fullmoveNumber)
        ].joined(separator: " ")
    }

    static func decode(_ fen: String) -> GameState? {
        let fields = fen.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        guard fields.count == 6 else { return nil }
        let rows = fields[0].split(separator: "/", omittingEmptySubsequences: false)
        guard rows.count == 8 else { return nil }

        var board = ChessBoard()
        var whiteKings = 0
        var blackKings = 0
        for (index, row) in rows.enumerated() {
            var file = 0
            for character in row {
                if let digit = character.wholeNumberValue, character.isASCII {
                    guard (1...8).contains(digit) else { return nil }
                    file += digit
                } else {
                    let lower = String(character).lowercased()
                    guard let type = letters.first(where: { $0.value == lower })?.key,
                          file < 8 else { return nil }
                    let color: ChessPieceColor = character.isUppercase ? .white : .black
                    if type == .king {
                        if color == .white { whiteKings += 1 } else { blackKings += 1 }
                    }
                    board.setPiece(ChessPiece(type: type, color: color),
                                   at: ChessPosition(file: file, rank: 7 - index))
                    file += 1
                }
                guard file <= 8 else { return nil }
            }
            guard file == 8 else { return nil }
        }
        guard whiteKings == 1, blackKings == 1 else { return nil }
        guard fields[1] == "w" || fields[1] == "b" else { return nil }

        var rights: CastlingRights = []
        if fields[2] != "-" {
            for c in fields[2] {
                switch c {
                case "K": rights.insert(.whiteKingside)
                case "Q": rights.insert(.whiteQueenside)
                case "k": rights.insert(.blackKingside)
                case "q": rights.insert(.blackQueenside)
                default: return nil
                }
            }
        }

        var enPassant: ChessPosition?
        if fields[3] != "-" {
            let chars = Array(fields[3].utf8)
            guard chars.count == 2, (97...104).contains(chars[0]), (49...56).contains(chars[1]) else {
                return nil
            }
            enPassant = ChessPosition(file: Int(chars[0] - 97), rank: Int(chars[1] - 49))
        }
        guard let halfmove = Int(fields[4]), halfmove >= 0,
              let fullmove = Int(fields[5]), fullmove >= 1 else { return nil }

        return GameState(
            board: board,
            sideToMove: fields[1] == "w" ? .white : .black,
            castlingRights: rights,
            enPassantSquare: enPassant,
            halfmoveClock: halfmove,
            fullmoveNumber: fullmove
        )
    }
}

nonisolated struct SavedGame: Codable, Identifiable, Equatable, Sendable {
    var version: Int = 1
    var id: UUID
    var initialFEN: String
    var fen: String
    var moves: [String]
    var mode: String
    var computerStrength: String
    var humanColor: ChessPieceColor
    var orientation: String
    var boardFlipped: Bool
    var timeControl: TimeControl?
    var clock: ChessClock?
    var pieceTheme: String
    var boardTheme: String
    var status: GameStatus
    var pendingDrawOffer: ChessPieceColor?
    var updatedAt: TimeInterval

    var isActive: Bool { !status.isTerminal }

    var configuration: PlayConfiguration? {
        guard let mode = PlayMode(rawValue: mode),
              let strength = ComputerStrength(rawValue: computerStrength),
              let orientation = BoardOrientationPreference(rawValue: orientation) else { return nil }
        var configuration: PlayConfiguration
        switch mode {
        case .passAndPlay:
            configuration = .passAndPlay
        case .table:
            configuration = .table
        case .vsComputer:
            configuration = .vsComputer(humanColor: humanColor, strength: strength)
        }
        configuration.orientation = orientation
        configuration.timeControl = timeControl
        return configuration
    }

    var modeTitle: String {
        switch PlayMode(rawValue: mode) {
        case .vsComputer:
            return "vs Computer · \(ComputerStrength(rawValue: computerStrength)?.title ?? "Casual")"
        case .table:
            return "Table Mode"
        default:
            return "Two Player"
        }
    }

    var summary: String {
        let fullMoves = max(1, Int(fen.split(separator: " ").last ?? "1") ?? 1)
        var parts = [modeTitle]
        if let timeControl, timeControl.isValid { parts.append(timeControl.title) }
        parts.append(moves.isEmpty ? "No moves yet" : "Move \(fullMoves)")
        return parts.joined(separator: " · ")
    }

    func restoredGame() -> ChessGame? {
        guard version == 1, moves.count <= 2000,
              let initial = ChessFEN.decode(initialFEN),
              configuration != nil else { return nil }
        if let timeControl, !timeControl.isValid { return nil }
        if let clock, !clock.isValid || clock.control != timeControl { return nil }
        if (clock == nil) != (timeControl == nil) { return nil }

        let engine = ChessEngine()
        var game = ChessGame(state: initial, engine: engine)
        for uci in moves {
            guard game.isActive,
                  let move = engine.legalMoves(in: game.state).first(where: { $0.uci == uci }) else {
                return nil
            }
            game.play(move, using: engine)
        }
        guard ChessFEN.encode(game.state) == fen,
              game.restorePersistenceState(status: status, pendingDrawOffer: pendingDrawOffer) else {
            return nil
        }
        return game
    }
}

protocol SavedGamesCloudStoring: AnyObject {
    func loadSavedGames() -> Data?
    func storeSavedGames(_ data: Data)
    var onSavedGamesChange: (() -> Void)? { get set }
}

final class ICloudSavedGamesStore: SavedGamesCloudStoring {
    private let store = NSUbiquitousKeyValueStore.default
    private let key = "chessme.savedGames.v1"
    private nonisolated(unsafe) var observer: NSObjectProtocol?
    var onSavedGamesChange: (() -> Void)?

    init() {
        observer = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: store,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.onSavedGamesChange?()
            }
        }
        store.synchronize()
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func loadSavedGames() -> Data? { store.data(forKey: key) }
    func storeSavedGames(_ data: Data) { store.set(data, forKey: key) }
}

final class SavedGamesStore: ObservableObject {
    static let localKey = "chessme.savedGames.v1"
    nonisolated static let maximumGames = 5
    nonisolated static let maximumBytes = 100_000

    @Published private(set) var games: [SavedGame] = []
    private weak var activeViewModel: GameViewModel?

    func claim(_ viewModel: GameViewModel) {
        if let activeViewModel, activeViewModel !== viewModel {
            activeViewModel.detachPersistence()
        }
        activeViewModel = viewModel
    }

    private let defaults: UserDefaults
    private let cloud: SavedGamesCloudStoring?
    private let now: () -> TimeInterval
    private var lastCloudWrite: TimeInterval = 0

    init(
        defaults: UserDefaults = .standard,
        cloud: SavedGamesCloudStoring? = nil,
        now: @escaping () -> TimeInterval = { Date().timeIntervalSince1970 }
    ) {
        self.defaults = defaults
        self.cloud = cloud
        self.now = now
        games = Self.decode(defaults.data(forKey: Self.localKey))
        cloud?.onSavedGamesChange = { [weak self] in
            self?.synchronize()
        }
        synchronize()
    }

    var activeGames: [SavedGame] { games.filter(\.isActive) }
    var latestActive: SavedGame? { activeGames.first }

    func game(id: UUID) -> SavedGame? {
        games.first { $0.id == id }
    }

    func save(_ saved: SavedGame, deferCloud: Bool = false) {
        var record = saved
        var time = now()
        let merged = Self.merge(games, Self.decode(cloud?.loadSavedGames()))
        // Merge first so a local move doesn't discard another device's games.
        if let previous = merged.first(where: { $0.id == record.id }) {
            time = max(time, previous.updatedAt + 0.001)
        }
        record.updatedAt = time
        let result = Self.trim(merged.filter { $0.id != record.id } + [record])
        persist(result.games, data: result.data)
        if !deferCloud || now() - lastCloudWrite >= 30 {
            upload(result.data)
        }
        if games != result.games {
            games = result.games
        }
    }

    func synchronize() {
        let remote = Self.decode(cloud?.loadSavedGames())
        let merged = Self.trim(Self.merge(games, remote))
        if merged.games != games {
            games = merged.games
            activeViewModel?.receiveSavedGames()
        }
        if !merged.games.isEmpty {
            persist(merged.games, data: merged.data)
            if cloud != nil && merged.games != remote {
                upload(merged.data)
            }
        }
    }

    nonisolated static func merge(_ local: [SavedGame], _ remote: [SavedGame]) -> [SavedGame] {
        var byID: [UUID: SavedGame] = [:]
        for candidate in local + remote {
            guard candidate.updatedAt.isFinite, candidate.version == 1 else { continue }
            if let existing = byID[candidate.id] {
                if candidate.updatedAt > existing.updatedAt {
                    byID[candidate.id] = candidate
                } else if candidate.updatedAt == existing.updatedAt && candidate != existing {
                    let a = (try? encoder().encode(candidate)) ?? Data()
                    let b = (try? encoder().encode(existing)) ?? Data()
                    if b.lexicographicallyPrecedes(a) {
                        byID[candidate.id] = candidate
                    }
                }
            } else {
                byID[candidate.id] = candidate
            }
        }
        return ordered(Array(byID.values))
    }

    nonisolated private static func ordered(_ list: [SavedGame]) -> [SavedGame] {
        list.sorted {
            if $0.updatedAt != $1.updatedAt { return $0.updatedAt > $1.updatedAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    nonisolated private static func trim(_ list: [SavedGame]) -> (games: [SavedGame], data: Data) {
        var result = Array(ordered(list).prefix(maximumGames))
        var data = (try? encoder().encode(result)) ?? Data()
        while data.count > maximumBytes && !result.isEmpty {
            result.removeLast()
            data = (try? encoder().encode(result)) ?? Data()
        }
        return (result, data)
    }

    nonisolated private static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }

    nonisolated private static func decode(_ data: Data?) -> [SavedGame] {
        guard let data else { return [] }
        return (try? JSONDecoder().decode([SavedGame].self, from: data)) ?? []
    }

    private func persist(_ list: [SavedGame], data: Data) {
        if defaults.data(forKey: Self.localKey) != data {
            defaults.set(data, forKey: Self.localKey)
        }
    }

    private func upload(_ data: Data) {
        guard let cloud else { return }
        if cloud.loadSavedGames() != data {
            cloud.storeSavedGames(data)
        }
        lastCloudWrite = now()
    }
}

private struct SavedGamesEnvironmentKey: EnvironmentKey {
    static let defaultValue: SavedGamesStore? = nil
}

extension EnvironmentValues {
    var savedGames: SavedGamesStore? {
        get { self[SavedGamesEnvironmentKey.self] }
        set { self[SavedGamesEnvironmentKey.self] = newValue }
    }
}

#if DEBUG
extension SavedGame {
    @MainActor
    static func demo(finished: Bool = false, computer: Bool = false, timed: Bool = true) -> SavedGame? {
        let engine = ChessEngine()
        var game = ChessGame()
        let moves = finished
            ? ["e2e4", "e7e5", "f1c4", "b8c6", "d1h5", "g8f6", "h5f7"]
            : ["e2e4", "e7e5", "g1f3", "b8c6", "f1c4", "f8c5"]
        let arguments = ProcessInfo.processInfo.arguments
        var demoMoves = moves
        if arguments.contains("-demo-middle") {
            demoMoves = "e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6 e1g1 e8g8 b1d2 a7a6 f1e1 c8e6 c4e6 f7e6 b2b4 c5b6 a2a4 a6a5 b4b5 c6e7 d2c4 e7g6".components(separatedBy: " ")
        } else if arguments.contains("-demo-start") {
            demoMoves = []
        }
        for uci in demoMoves {
            guard let move = engine.legalMoves(in: game.state).first(where: { $0.uci == uci }) else {
                return nil
            }
            game.play(move, using: engine)
        }
        var configuration = computer ? PlayConfiguration.vsComputer(strength: .casual) : .passAndPlay
        configuration.orientation = .whiteFixed
        if timed {
            configuration.timeControl = TimeControl(minutes: 10)
        }
        var clock = configuration.timeControl.map { ChessClock(control: $0, active: game.currentTurn) }
        if clock != nil {
            clock?.advance(by: 28)
            clock?.setActive(.black)
            clock?.advance(by: 41)
            clock?.setActive(game.currentTurn)
        }
        var saved = SavedGame(
            id: UUID(uuidString: "C4E55E00-0000-4000-8000-000000000001")!,
            initialFEN: ChessFEN.encode(game.initialState),
            fen: ChessFEN.encode(game.state),
            moves: demoMoves,
            mode: configuration.mode.rawValue,
            computerStrength: configuration.computerStrength.rawValue,
            humanColor: configuration.humanColor,
            orientation: configuration.orientation.rawValue,
            boardFlipped: false,
            timeControl: configuration.timeControl,
            clock: clock,
            pieceTheme: "ceramic",
            boardTheme: "ceramic",
            status: game.status,
            pendingDrawOffer: nil,
            updatedAt: Date().timeIntervalSince1970
        )
        if arguments.contains("-demo-flipped") {
            saved.orientation = BoardOrientationPreference.blackFixed.rawValue
            saved.boardFlipped = true
        }
        return saved
    }
}
#endif
