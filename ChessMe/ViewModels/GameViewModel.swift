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
    @Published private(set) var orientationPreference: BoardOrientationPreference
    @Published private(set) var isComputerThinking = false
    @Published var boardFlipped = false

    let configuration: PlayConfiguration
    private let engine: ChessEngine
    private let computerOpponent: ComputerOpponent
    private var computerJobID = UUID()

    var boardState: ChessBoardState {
        game.boardState
    }

    var lastMove: Move? {
        game.playedMoves.last?.move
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
        switch game.status {
        case .check, .checkmate:
            return game.state.board.kingPosition(of: game.currentTurn)
        default:
            return nil
        }
    }

    var placedPieces: [PlacedPiece] {
        var pieces: [PlacedPiece] = []
        game.state.board.forEachPiece { position, piece in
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
        !game.playedMoves.isEmpty && pendingPromotion == nil && game.pendingDrawOfferFrom == nil
    }

    var canResign: Bool {
        game.isActive && pendingPromotion == nil && game.pendingDrawOfferFrom == nil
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
        engine: ChessEngine = ChessEngine()
    ) {
        self.game = game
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
        guard let pendingPromotion,
              let move = pendingPromotion.options.first(where: { $0.promotion == type })
        else {
            return
        }

        apply(move)
    }

    func undo() {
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
        scheduleComputerTurnIfNeeded()
    }

    func resign() {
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
    }

    func offerDraw() {
        guard canOfferDraw else {
            return
        }

        var updated = game
        updated.offerDraw(from: game.currentTurn)
        game = updated
        selectedPosition = nil
        scheduleComputerDrawResponseIfNeeded()
    }

    func acceptDraw() {
        var updated = game
        updated.acceptDraw()
        game = updated
    }

    func declineDraw() {
        var updated = game
        updated.declineDraw()
        game = updated
    }

    func startNewGame() {
        computerJobID = UUID()
        isComputerThinking = false
        game = ChessGame()
        selectedPosition = nil
        pendingPromotion = nil
        orientationPreference = configuration.orientation
        boardFlipped = configuration.orientation == .blackFixed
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
        scheduleComputerTurnIfNeeded()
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
        game.state.board.forEachPiece { _, piece in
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
        game.state.board.forEachPiece { _, piece in
            guard piece.color == color else { return }
            total += Self.pieceValues[piece.type, default: 0]
        }
        return total
    }

    private func apply(_ move: Move) {
        var updated = game
        updated.play(move, using: engine)
        game = updated
        selectedPosition = nil
        pendingPromotion = nil
        scheduleComputerTurnIfNeeded()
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
