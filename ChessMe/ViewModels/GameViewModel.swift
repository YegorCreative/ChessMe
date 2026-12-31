import Foundation
import Combine

struct PendingPromotion: Equatable {
    let from: ChessPosition
    let to: ChessPosition
    let options: [Move]
}

enum BoardInteractionResult: Equatable {
    case ignored
    case selected
    case deselected
    case switched
    case moved
    case promotionPending
    case illegal
}

final class GameViewModel: ObservableObject {
    @Published private(set) var game: ChessGame
    @Published private(set) var selectedPosition: ChessPosition?
    @Published private(set) var pendingPromotion: PendingPromotion?
    @Published private(set) var orientationPreference: BoardOrientationPreference {
        didSet {
            if oldValue != orientationPreference { onStateChange?() }
        }
    }
    @Published private(set) var isComputerThinking = false
    @Published var boardFlipped = false {
        didSet {
            if oldValue != boardFlipped { onStateChange?() }
        }
    }
    @Published private(set) var clock: ChessClock?
    @Published private(set) var isClockPaused = false
    @Published private(set) var reviewPly: Int?
    private var reviewedGame: ChessGame?

    var isReviewing: Bool { reviewPly != nil }

    var canReview: Bool {
        !game.playedMoves.isEmpty && pendingPromotion == nil
            && game.pendingDrawOfferFrom == nil && !isClockPaused
    }

    var playbackPly: Int { reviewPly ?? game.playedMoves.count }

    private var displayedGame: ChessGame {
        if isReviewing, let reviewedGame { return reviewedGame }
        return game
    }

    var reviewTitle: String {
        guard let reviewPly else { return "" }
        var number = 0
        for index in 0..<min(reviewPly, game.playedMoves.count) {
            if index == 0 || game.playedMoves[index].color == .white {
                number += 1
            }
        }
        return "Reviewing move " + String(number)
    }

    var reviewDetail: String {
        guard let reviewPly else { return "" }
        guard reviewPly > 0, reviewPly <= game.playedMoves.count else { return "Start position" }
        return game.playedMoves[reviewPly - 1].san
    }

    func review(at ply: Int) {
        guard canReview, ply >= 0, ply <= game.playedMoves.count else { return }
        var replay: ChessGame
        if isReviewing, let current = reviewPly, let reviewedGame, current <= ply {
            replay = reviewedGame
        } else {
            replay = ChessGame(state: game.initialState, engine: engine)
        }
        for index in replay.playedMoves.count..<ply {
            replay.play(game.playedMoves[index].move, using: engine)
        }
        selectedPosition = nil
        reviewedGame = replay
        reviewPly = ply
    }

    func reviewStart() { review(at: 0) }
    func reviewEnd() { review(at: game.playedMoves.count) }
    func reviewBack() {
        let previous = playbackPly - 1
        if previous >= 0 { review(at: previous) }
    }
    func reviewForward() {
        guard isReviewing else { return }
        let next = playbackPly + 1
        if next <= game.playedMoves.count { review(at: next) }
    }
    func returnToLive() {
        reviewedGame = nil
        reviewPly = nil
        selectedPosition = nil
    }

    var onStateChange: (() -> Void)?
    private let clockNow: () -> TimeInterval
    private var clockLastTick: TimeInterval?
    private var clockTask: Task<Void, Never>?
    private var clockScreenActive = false
    private var clockAutomatic = true
    private var lastClockSave: TimeInterval = 0

    let configuration: PlayConfiguration
    private let engine: ChessEngine
    private let computerOpponent: ComputerOpponent
    private var computerJobID = UUID()

    var boardState: ChessBoardState {
        displayedGame.boardState
    }

    var lastMove: Move? {
        displayedGame.playedMoves.last?.move
    }

    var boardOrientation: BoardOrientation {
        if configuration.mode == .table {
            return .whiteAtBottom
        }

        switch resolvedOrientation {
        case .whiteFixed:
            return .whiteAtBottom
        case .blackFixed:
            return .blackAtBottom
        case .flipEachTurn:
            return game.currentTurn == .black ? .blackAtBottom : .whiteAtBottom
        }
    }

    var resolvedOrientation: BoardOrientationPreference {
        if configuration.mode == .table {
            return .whiteFixed
        }
        return orientationPreference
    }

    var selectedLegalMoves: [Move] {
        guard canInteractWithBoard, let selectedPosition else {
            return []
        }

        return engine.legalMoves(from: selectedPosition, in: game.state)
    }

    var checkedKingPosition: ChessPosition? {
        let displayed = displayedGame
        switch displayed.status {
        case .check, .checkmate:
            return displayed.state.board.kingPosition(of: displayed.currentTurn)
        default:
            return nil
        }
    }

    var placedPieces: [PlacedPiece] {
        var pieces: [PlacedPiece] = []
        displayedGame.state.board.forEachPiece { position, piece in
            pieces.append(
                PlacedPiece(id: piece.id, type: piece.type, color: piece.color, position: position)
            )
        }
        return pieces
    }

    var displaySquares: [BoardSquareDisplayModel] {
        let lastMove = lastMove
        let legalMoves = selectedLegalMoves
        let checkedKing = checkedKingPosition

        return boardState.squares.map { square in
            let isCapture = legalMoves.contains { $0.to == square.position && $0.isCapture }
            let isQuiet = legalMoves.contains { $0.to == square.position && !$0.isCapture }
            return BoardSquareDisplayModel(
                square: square,
                isSelected: square.position == selectedPosition,
                isLastMove: lastMove.map { $0.from == square.position || $0.to == square.position } ?? false,
                isLegalDestination: isQuiet,
                isCaptureDestination: isCapture,
                isCheckedKing: checkedKing == square.position
            )
        }
    }

    var boardSquareCount: Int {
        boardState.squareCount
    }

    var currentTurnText: String {
        game.currentTurn == .white ? "White to move" : "Black to move"
    }

    var statusText: String {
        if isComputerThinking {
            return "ChessMe is thinking…"
        }
        return game.status.displayText(sideToMove: game.currentTurn)
    }

    func playerName(for color: ChessPieceColor) -> String {
        switch configuration.participant(for: color) {
        case .human:
            if configuration.mode == .vsComputer {
                return "You"
            }
            return color == .white ? "White" : "Black"
        case .computer:
            return "ChessMe"
        }
    }

    func playerDetail(for color: ChessPieceColor) -> String? {
        guard configuration.mode == .vsComputer, configuration.participant(for: color) == .human else {
            return nil
        }
        return color == .white ? "White" : "Black"
    }

    var isGameOver: Bool {
        game.status.isTerminal
    }

    var canInteractWithBoard: Bool {
        game.isActive
            && !isReviewing
            && !isClockPaused
            && pendingPromotion == nil
            && game.pendingDrawOfferFrom == nil
            && !isComputerThinking
            && isHumanTurn
    }

    var isHumanTurn: Bool {
        configuration.participant(for: game.currentTurn) == .human
    }

    var isComputerTurn: Bool {
        configuration.participant(for: game.currentTurn) == .computer
    }

    var computerIsReady: Bool {
        computerOpponent.isReady
    }

    var canUndo: Bool {
        switch game.status {
        case .timeout, .drawByTimeoutInsufficientMaterial:
            return false
        default:
            return !isReviewing && !isClockPaused && !game.playedMoves.isEmpty
                && pendingPromotion == nil && game.pendingDrawOfferFrom == nil
        }
    }

    var canResign: Bool {
        !isReviewing && game.isActive && pendingPromotion == nil && game.pendingDrawOfferFrom == nil
    }

    var canOfferDraw: Bool {
        canResign && isHumanTurn && !isComputerThinking
    }

    var canResignOrOfferDraw: Bool {
        canResign
    }

    var drawOfferFrom: ChessPieceColor? {
        game.pendingDrawOfferFrom
    }

    var promotionChoices: [ChessPieceType] {
        pendingPromotion?.options.compactMap(\.promotion) ?? []
    }

    var whiteToMove: Bool {
        game.currentTurn == .white
    }

    init(
        game: ChessGame = ChessGame(),
        configuration: PlayConfiguration = .passAndPlay,
        engine: ChessEngine = ChessEngine(),
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.game = game
        self.clockNow = now
        self.clock = configuration.timeControl.map { ChessClock(control: $0, active: game.currentTurn) }
        self.configuration = configuration
        self.orientationPreference = configuration.orientation
        self.engine = engine
        self.computerOpponent = ComputerOpponent(strength: configuration.computerStrength)
        if configuration.orientation == .blackFixed {
            boardFlipped = true
        }
    }

    func toggleSelection(at position: ChessPosition) {
        _ = handleTap(at: position)
    }

    @discardableResult
    func handleTap(at position: ChessPosition) -> BoardInteractionResult {
        guard canInteractWithBoard else {
            return .ignored
        }

        if selectedPosition == position {
            selectedPosition = nil
            return .deselected
        }

        if let piece = boardState.piece(at: position), piece.color == game.currentTurn {
            let switched = selectedPosition != nil
            selectedPosition = position
            return switched ? .switched : .selected
        }

        guard let source = selectedPosition else {
            return .ignored
        }

        return attemptMove(from: source, to: position)
    }

    @discardableResult
    func attemptMove(from source: ChessPosition, to destination: ChessPosition) -> BoardInteractionResult {
        guard canInteractWithBoard else {
            return .ignored
        }

        let candidates = engine.legalMoves(from: source, in: game.state)
            .filter { $0.to == destination }
        guard !candidates.isEmpty else {
            return selectedPosition == nil ? .ignored : .illegal
        }

        if candidates.count > 1, candidates.allSatisfy(\.isPromotion) {
            pendingPromotion = PendingPromotion(from: source, to: destination, options: candidates)
            selectedPosition = nil
            return .promotionPending
        }

        apply(candidates[0])
        return .moved
    }

    func choosePromotion(_ type: ChessPieceType) {
        guard !isReviewing, let pendingPromotion,
              let move = pendingPromotion.options.first(where: { $0.promotion == type })
        else {
            return
        }

        apply(move)
    }

    func undo() {
        updateClock()
        guard canUndo else {
            return
        }

        computerJobID = UUID()
        isComputerThinking = false
        selectedPosition = nil
        pendingPromotion = nil

        var plies = 1
        if configuration.mode == .vsComputer,
           let last = game.playedMoves.last,
           configuration.participant(for: last.color) == .computer
        {
            plies = 2
        }

        var updated = game
        updated.takeBack(plies: plies, using: engine)
        game = updated
        clock?.setActive(updated.currentTurn)
        refreshClockRunning()
        onStateChange?()
        scheduleComputerTurnIfNeeded()
    }

    func resign() {
        updateClock()
        guard canResign else {
            return
        }

        let loser = configuration.mode == .vsComputer ? configuration.humanColor : game.currentTurn
        var updated = game
        updated.resign(by: loser)
        game = updated
        selectedPosition = nil
        computerJobID = UUID()
        isComputerThinking = false
        refreshClockRunning()
        onStateChange?()
    }

    func offerDraw() {
        guard canOfferDraw else {
            return
        }

        var updated = game
        updated.offerDraw(from: game.currentTurn)
        game = updated
        selectedPosition = nil
        onStateChange?()
        scheduleComputerDrawResponseIfNeeded()
    }

    func acceptDraw() {
        guard !isReviewing || configuration.mode == .vsComputer else { return }
        updateClock()
        var updated = game
        updated.acceptDraw()
        game = updated
        refreshClockRunning()
        onStateChange?()
    }

    func declineDraw() {
        guard !isReviewing || configuration.mode == .vsComputer else { return }
        var updated = game
        updated.declineDraw()
        game = updated
        onStateChange?()
    }

    func startNewGame() {
        stopClock()
        savedGameID = UUID()
        hasSavedGame = false
        clock = configuration.timeControl.map { ChessClock(control: $0, active: .white) }
        isClockPaused = false
        computerJobID = UUID()
        isComputerThinking = false
        returnToLive()
        game = ChessGame()
        selectedPosition = nil
        pendingPromotion = nil
        orientationPreference = configuration.orientation
        boardFlipped = configuration.orientation == .blackFixed
        refreshClockRunning()
        beginIfNeeded()
    }

    func flipBoard() {
        boardFlipped.toggle()
        orientationPreference = boardFlipped ? .blackFixed : .whiteFixed
    }

    func setOrientation(_ preference: BoardOrientationPreference) {
        orientationPreference = preference
        switch preference {
        case .whiteFixed:
            boardFlipped = false
        case .blackFixed:
            boardFlipped = true
        case .flipEachTurn:
            boardFlipped = game.currentTurn == .black
        }
    }

    func beginIfNeeded() {
        guard !persistenceDetached, !isComputerThinking else { return }
        scheduleComputerTurnIfNeeded()
        if game.pendingDrawOfferFrom != nil {
            scheduleComputerDrawResponseIfNeeded()
        }
    }

    func selectIfOwnPiece(at position: ChessPosition) {
        guard canInteractWithBoard else {
            return
        }

        guard let piece = boardState.piece(at: position), piece.color == game.currentTurn else {
            return
        }

        selectedPosition = position
    }

    func capturedPieces(of color: ChessPieceColor) -> [ChessPieceType] {
        var remaining: [ChessPieceType: Int] = [:]
        displayedGame.state.board.forEachPiece { _, piece in
            guard piece.color == color else { return }
            remaining[piece.type, default: 0] += 1
        }

        var captured: [ChessPieceType] = []
        let order: [ChessPieceType] = [.queen, .rook, .bishop, .knight, .pawn]
        for type in order {
            let missing = Self.startingCounts[type, default: 0] - remaining[type, default: 0]
            if missing > 0 {
                captured.append(contentsOf: repeatElement(type, count: missing))
            }
        }
        return captured
    }

    func materialScore(for color: ChessPieceColor) -> Int {
        let advantage = materialValue(of: .white) - materialValue(of: .black)
        if color == .white {
            return max(0, advantage)
        }
        return max(0, -advantage)
    }

    private func materialValue(of color: ChessPieceColor) -> Int {
        var total = 0
        displayedGame.state.board.forEachPiece { _, piece in
            guard piece.color == color else { return }
            total += Self.pieceValues[piece.type, default: 0]
        }
        return total
    }

    private func apply(_ move: Move) {
        updateClock()
        guard game.isActive, engine.isLegal(move, in: game.state) else { return }
        guard !isReviewing || isComputerTurn else { return }

        // Don't let a manually paused game advance through a pending promotion.
        if isClockPaused && isHumanTurn { return }

        var updated = game
        updated.play(move, using: engine)
        game = updated
        clock?.completeMove(next: updated.currentTurn, addIncrement: updated.isActive)
        refreshClockRunning()
        selectedPosition = nil
        pendingPromotion = nil
        onStateChange?()
        scheduleComputerTurnIfNeeded()
    }

    var isClockRunning: Bool { clockLastTick != nil }

    func activateClock(automatic: Bool = true) {
        clockScreenActive = true
        clockAutomatic = automatic
        refreshClockRunning()
    }

    func suspendClock() {
        updateClock()
        clockScreenActive = false
        stopClock()
        if clock != nil { onStateChange?() }
    }

    func toggleClockPause() {
        guard clock != nil, game.isActive else { return }
        updateClock()
        guard game.isActive else { return }
        isClockPaused.toggle()
        selectedPosition = nil
        refreshClockRunning()
        onStateChange?()
    }

    func updateClock() {
        guard let last = clockLastTick, var current = clock else { return }
        let now = clockNow()
        clockLastTick = now
        current.advance(by: now - last)
        if current != clock {
            clock = current
        }
        if let flagged = current.flagged, game.isActive {
            var updated = game
            updated.flag(color: flagged, using: engine)
            game = updated
            selectedPosition = nil
            pendingPromotion = nil
            computerJobID = UUID()
            isComputerThinking = false
            stopClock()
            onStateChange?()
        } else if now - lastClockSave >= 5 {
            lastClockSave = now
            if clock != nil { onPeriodicSave?() }
        }
    }

    private func refreshClockRunning() {
        guard clock != nil, game.isActive, clockScreenActive, !isClockPaused else {
            stopClock()
            return
        }
        if clockLastTick == nil {
            let now = clockNow()
            clockLastTick = now
            lastClockSave = now
        }
        guard clockAutomatic, clockTask == nil else { return }
        clockTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }
                guard !Task.isCancelled, let self else { return }
                self.updateClock()
            }
        }
    }

    private func stopClock() {
        clockLastTick = nil
        clockTask?.cancel()
        clockTask = nil
    }

    var onPeriodicSave: (() -> Void)?
    private(set) var savedGameID = UUID()
    var hasSavedGame = false

    func restoreClock(_ saved: ChessClock?, gameID: UUID) {
        stopClock()
        clock = saved
        clock?.setActive(game.currentTurn)
        savedGameID = gameID
        hasSavedGame = true
        refreshClockRunning()
    }

    func replaceWithRemoteGame(_ savedGame: ChessGame, clock savedClock: ChessClock?,
                               orientation: BoardOrientationPreference, flipped: Bool) {
        stopClock()
        computerJobID = UUID()
        isComputerThinking = false
        let previousReview = reviewPly
        let previousMoves = game.playedMoves
        let sameOpening = ChessFEN.encode(game.initialState) == ChessFEN.encode(savedGame.initialState)
        returnToLive()
        game = savedGame
        if let previousReview, sameOpening, previousReview <= savedGame.playedMoves.count,
           Array(previousMoves.prefix(previousReview)) == Array(savedGame.playedMoves.prefix(previousReview)) {
            review(at: previousReview)
        }
        selectedPosition = nil
        pendingPromotion = nil
        orientationPreference = orientation
        boardFlipped = flipped
        clock = savedClock
        clock?.setActive(savedGame.currentTurn)
        refreshClockRunning()
        beginIfNeeded()
    }

    deinit {
        clockTask?.cancel()
    }


    private var savedStore: SavedGamesStore?
    private weak var savedPreferences: AppPreferences?
    private var applyingSavedState = false
    private var persistenceDetached = false

    func restoreSavedSettings(orientation: BoardOrientationPreference, flipped: Bool) {
        orientationPreference = orientation
        boardFlipped = flipped
    }

    func attachPersistence(
        store: SavedGamesStore,
        preferences: AppPreferences,
        restoring: Bool
    ) {
        guard savedStore == nil else { return }
        savedStore = store
        savedPreferences = preferences
        store.claim(self)

        if restoring, let saved = store.game(id: savedGameID) {
            restoreAppearance(saved)
        }
        onStateChange = { [weak self] in
            self?.saveCurrentGame(periodic: false)
        }
        onPeriodicSave = { [weak self] in
            self?.saveCurrentGame(periodic: true)
        }
    }

    func detachPersistence() {
        persistenceDetached = true
        onStateChange = nil
        onPeriodicSave = nil
        suspendClock()
        computerJobID = UUID()
        isComputerThinking = false
    }

    func saveCurrentGame(periodic: Bool = false) {
        guard !applyingSavedState, !persistenceDetached,
              let store = savedStore, let preferences = savedPreferences else { return }

        if !hasSavedGame {
            let consumedTime: Bool
            if let clock {
                consumedTime = clock.white != clock.control.initialSeconds
                    || clock.black != clock.control.initialSeconds
            } else {
                consumedTime = false
            }
            guard !game.playedMoves.isEmpty || consumedTime else { return }
        }

        let saved = SavedGame(
            id: savedGameID,
            initialFEN: ChessFEN.encode(game.initialState),
            fen: ChessFEN.encode(game.state),
            moves: game.playedMoves.map { $0.move.uci },
            mode: configuration.mode.rawValue,
            computerStrength: configuration.computerStrength.rawValue,
            humanColor: configuration.humanColor,
            orientation: orientationPreference.rawValue,
            boardFlipped: boardFlipped,
            timeControl: configuration.timeControl,
            clock: clock,
            pieceTheme: preferences.pieceTheme.rawValue,
            boardTheme: preferences.boardTheme.rawValue,
            status: game.status,
            pendingDrawOffer: game.pendingDrawOfferFrom,
            updatedAt: 0
        )
        hasSavedGame = true
        store.save(saved, deferCloud: periodic)
    }

    func saveCurrentClockSnapshot() {
        updateClock()
        saveCurrentGame()
    }

    func receiveSavedGames() {
        guard !persistenceDetached, hasSavedGame,
              let saved = savedStore?.game(id: savedGameID),
              let restored = saved.restoredGame() else { return }
        applyingSavedState = true
        let orientation = BoardOrientationPreference(rawValue: saved.orientation) ?? configuration.orientation
        replaceWithRemoteGame(
            restored,
            clock: saved.clock,
            orientation: orientation,
            flipped: saved.boardFlipped
        )
        restoreAppearance(saved)
        applyingSavedState = false
    }

    private func restoreAppearance(_ saved: SavedGame) {
        guard let preferences = savedPreferences else { return }
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-demo-saved"), arguments.contains("-demo-theme") {
            return
        }
        #endif
        let piece = PieceTheme.migrated(from: saved.pieceTheme)
        let board = BoardTheme.migrated(from: saved.boardTheme) ?? piece.defaultBoardTheme
        if preferences.pieceTheme != piece {
            preferences.pieceTheme = piece
        }
        if preferences.boardTheme != board {
            preferences.boardTheme = board
        }
    }

    private func scheduleComputerDrawResponseIfNeeded() {
        guard let offer = game.pendingDrawOfferFrom,
              configuration.participant(for: offer.nextTurn) == .computer
        else {
            return
        }

        let snapshot = game.state
        let computerColor = offer.nextTurn
        let opponent = computerOpponent
        let job = computerJobID

        Task.detached(priority: .userInitiated) {
            let accept = opponent.acceptsDraw(in: snapshot, computerColor: computerColor)
            await MainActor.run {
                guard self.computerJobID == job, self.game.pendingDrawOfferFrom == offer else {
                    return
                }
                if accept {
                    self.acceptDraw()
                } else {
                    self.declineDraw()
                }
            }
        }
    }

    private func scheduleComputerTurnIfNeeded() {
        guard configuration.mode == .vsComputer,
              isComputerTurn,
              game.isActive,
              pendingPromotion == nil,
              computerOpponent.isReady
        else {
            isComputerThinking = false
            return
        }

        let job = UUID()
        computerJobID = job
        isComputerThinking = true
        selectedPosition = nil
        let snapshot = game.state
        let engine = engine
        let opponent = computerOpponent

        Task.detached(priority: .userInitiated) {
            let move = await opponent.chooseMove(in: snapshot, using: engine)
            await MainActor.run {
                guard self.computerJobID == job else {
                    return
                }
                self.isComputerThinking = false
                guard let move, self.game.isActive else {
                    return
                }
                self.apply(move)
            }
        }
    }

    private static let startingCounts: [ChessPieceType: Int] = [
        .pawn: 8,
        .knight: 2,
        .bishop: 2,
        .rook: 2,
        .queen: 1,
        .king: 1,
    ]

    private static let pieceValues: [ChessPieceType: Int] = [
        .pawn: 1,
        .knight: 3,
        .bishop: 3,
        .rook: 5,
        .queen: 9,
        .king: 0,
    ]
}
