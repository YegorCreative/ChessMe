import Foundation

nonisolated struct PlayedMove: Hashable, Codable, Sendable {
    let move: Move
    let san: String
    let color: ChessPieceColor
}

nonisolated struct ChessGame: Hashable, Sendable {
    private(set) var state: GameState
    private(set) var status: GameStatus
    private(set) var playedMoves: [PlayedMove]
    private(set) var positionHistory: [PositionKey]
    private(set) var pendingDrawOfferFrom: ChessPieceColor?

    init(state: GameState = .standard, engine: ChessEngine = ChessEngine()) {
        self.state = state
        self.playedMoves = []
        self.pendingDrawOfferFrom = nil
        let key = engine.positionKey(for: state)
        self.positionHistory = [key]
        self.status = engine.status(of: state, repetitionCount: 1)
    }

    var boardState: ChessBoardState {
        ChessBoardState(board: state.board)
    }

    var currentTurn: ChessPieceColor {
        state.sideToMove
    }

    var isActive: Bool {
        !status.isTerminal
    }

    mutating func play(_ move: Move, using engine: ChessEngine = ChessEngine()) {
        guard isActive, engine.isLegal(move, in: state) else {
            return
        }

        let san = engine.san(for: move, in: state)
        let movingColor = state.sideToMove
        state = engine.apply(move, to: state)
        playedMoves.append(PlayedMove(move: move, san: san, color: movingColor))
        pendingDrawOfferFrom = nil
        let key = engine.positionKey(for: state)
        positionHistory.append(key)
        let repetitionCount = positionHistory.filter { $0 == key }.count
        status = engine.status(of: state, repetitionCount: repetitionCount)
    }

    mutating func resign(by color: ChessPieceColor) {
        guard isActive else {
            return
        }

        pendingDrawOfferFrom = nil
        status = .resigned(loser: color)
    }

    mutating func offerDraw(from color: ChessPieceColor) {
        guard isActive, pendingDrawOfferFrom == nil else {
            return
        }

        pendingDrawOfferFrom = color
    }

    mutating func acceptDraw() {
        guard isActive, pendingDrawOfferFrom != nil else {
            return
        }

        pendingDrawOfferFrom = nil
        status = .drawByAgreement
    }

    mutating func declineDraw() {
        pendingDrawOfferFrom = nil
    }

    mutating func reset() {
        self = ChessGame()
    }
}
