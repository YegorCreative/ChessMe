import Foundation

enum LessonCoach {
    static func evaluate(
        from: ChessPosition,
        to: ChessPosition,
        step: LessonStep,
        state: GameState,
        engine: ChessEngine
    ) -> LessonAttempt {
        guard from != to else {
            return .ignored
        }

        guard let moving = state.board.piece(at: from) else {
            return .ignored
        }

        let teachingPiece = state.board.piece(at: step.movablePiece)
        if from != step.movablePiece {
            let name = teachingPiece?.type.displayName.lowercased() ?? "piece"
            return .teaching("This lesson is about the \(name). Try moving that one.")
        }

        if let move = engine.legalMoves(from: from, in: state).first(where: { $0.to == to }) {
            if isObjectiveMet(move, step: step, state: state, engine: engine) {
                return .correct(move)
            }
            return .teaching(missedIdea(for: move, step: step, state: state, engine: engine))
        }

        return .teaching(explanation(from: from, to: to, piece: moving, step: step, state: state, engine: engine))
    }

    private static func isObjectiveMet(
        _ move: Move,
        step: LessonStep,
        state: GameState,
        engine: ChessEngine
    ) -> Bool {
        switch step.objective {
        case .anyLegalMove:
            return true
        case .landOn(let squares):
            return squares.contains(move.to)
        case .capture(let square):
            return move.to == square && move.isCapture
        case .giveCheck:
            let next = engine.apply(move, to: state)
            return engine.isInCheck(next.sideToMove, in: next)
        case .checkmate:
            return engine.isCheckmate(engine.apply(move, to: state))
        }
    }

    private static func missedIdea(
        for move: Move,
        step: LessonStep,
        state: GameState,
        engine: ChessEngine
    ) -> String {
        switch step.objective {
        case .anyLegalMove, .landOn:
            return step.missMessage ?? "That’s a legal move. Look for the idea we’re practicing."
        case .capture:
            return "That’s a legal move. Land on the other piece."
        case .giveCheck:
            return "That move is legal, but the king is not in check."
        case .checkmate:
            let next = engine.apply(move, to: state)
            if engine.isStalemate(next) {
                return "That is stalemate. The king is not in check, so the game is a draw."
            }
            if engine.isInCheck(next.sideToMove, in: next) {
                return "The king is in check, but it still has a way out."
            }
            return "Checkmate has to attack the king and leave it no escape."
        }
    }

    private static func explanation(
        from: ChessPosition,
        to: ChessPosition,
        piece: ChessPiece,
        step: LessonStep,
        state: GameState,
        engine: ChessEngine
    ) -> String {
        switch piece.type {
        case .rook:
            return rookExplanation(from: from, to: to, step: step, state: state, engine: engine)
        case .bishop:
            return bishopExplanation(from: from, to: to, step: step, state: state)
        case .knight:
            return knightExplanation(from: from, to: to, step: step, state: state)
        case .queen:
            return queenExplanation(from: from, to: to, piece: piece, state: state)
        case .king:
            return kingExplanation(from: from, to: to, piece: piece, state: state, engine: engine)
        case .pawn:
            return pawnExplanation(from: from, to: to, piece: piece, state: state)
        }
    }

    private static func queenExplanation(
        from: ChessPosition,
        to: ChessPosition,
        piece: ChessPiece,
        state: GameState
    ) -> String {
        if isKnightLeap(from, to) {
            return "The queen does not jump. She moves like a rook or a bishop."
        }

        if !isStraight(from, to), !isDiagonal(from, to) {
            return "The queen moves in a straight line or on a diagonal."
        }

        if isPathBlocked(from, to, on: state.board) {
            return "Pieces block the queen’s path."
        }

        if let occupant = state.board.piece(at: to), occupant.color == piece.color {
            return "You cannot capture your own piece."
        }

        return "The queen moves like a rook and a bishop. Try one of those lines."
    }

    private static func kingExplanation(
        from: ChessPosition,
        to: ChessPosition,
        piece: ChessPiece,
        state: GameState,
        engine: ChessEngine
    ) -> String {
        let fileDelta = abs(to.file - from.file)
        let rankDelta = abs(to.rank - from.rank)

        if fileDelta == 2, rankDelta == 0 {
            if engine.isInCheck(state.sideToMove, in: state) {
                return "You cannot castle out of check."
            }
            if isPathBlocked(from, to, on: state.board) {
                return "The king needs an empty path to castle."
            }
            return "Castling needs your rook on its starting square, and the king cannot pass through check."
        }

        if fileDelta > 1 || rankDelta > 1 {
            return "The king moves one square at a time."
        }

        if let occupant = state.board.piece(at: to) {
            if occupant.color == piece.color {
                return "You cannot capture your own piece."
            }
            return "That piece is protected. The king cannot take it."
        }

        if engine.isInCheck(state.sideToMove, in: state) {
            return "That square does not get the king out of check."
        }

        return "The king cannot step into check."
    }

    private static func pawnExplanation(
        from: ChessPosition,
        to: ChessPosition,
        piece: ChessPiece,
        state: GameState
    ) -> String {
        let rankDelta = to.rank - from.rank
        let fileDelta = abs(to.file - from.file)
        let forward = piece.color == .white ? rankDelta > 0 : rankDelta < 0
        let startingRank = piece.color == .white ? 1 : 6

        if !forward {
            return "Pawns never move backward or sideways."
        }

        if fileDelta == 0, abs(rankDelta) == 2, from.rank != startingRank {
            return "A pawn can move two squares only from its starting rank."
        }

        if fileDelta == 0, state.board.piece(at: to) != nil {
            return "Pawns capture diagonally, not straight ahead."
        }

        if fileDelta == 1, abs(rankDelta) == 1 {
            if state.enPassantSquare == to {
                return "En passant is only legal on the next move, right after the double step."
            }
            if state.board.piece(at: to) == nil {
                return "A pawn captures diagonally only when an opponent is there."
            }
            return "Pawns capture diagonally, onto the other piece."
        }

        return "Pawns move one square forward. Two squares, only from the start."
    }

    private static func rookExplanation(
        from: ChessPosition,
        to: ChessPosition,
        step: LessonStep,
        state: GameState,
        engine: ChessEngine
    ) -> String {
        if isDiagonal(from, to) {
            return "Rooks move straight — across or up and down. Try again."
        }

        if isKnightLeap(from, to) {
            return "That’s a knight’s idea. Rooks stay on the rank or file."
        }

        if isStraight(from, to), isPathBlocked(from, to, on: state.board) {
            return "Pieces block the rook’s path."
        }

        if isStraight(from, to),
           engine.legalMoves(from: from, in: state).contains(where: { $0.to == to })
        {
            return "That’s a legal rook move. Look for the idea we’re practicing."
        }

        if case .capture = step.objective, isStraight(from, to) {
            return "Rooks capture the same way they move — straight, onto the other piece."
        }

        return "Rooks move straight — across or up and down. Try again."
    }

    private static func bishopExplanation(
        from: ChessPosition,
        to: ChessPosition,
        step: LessonStep,
        state: GameState
    ) -> String {
        if isStraight(from, to) {
            return "Bishops don’t go straight. They travel on the diagonal."
        }

        if isKnightLeap(from, to) {
            return "That’s an L. Bishops stay on the diagonal."
        }

        if isDiagonal(from, to), isPathBlocked(from, to, on: state.board) {
            return "Pieces block the bishop’s path."
        }

        if squareColor(from) != squareColor(to) {
            return "Bishops stay on one color. This one never leaves the \(squareColor(from)) squares."
        }

        if case .capture = step.objective, isDiagonal(from, to) {
            return "Take along the diagonal — land on the other piece."
        }

        return "Bishops move diagonally. Try a square of the same color."
    }

    private static func knightExplanation(
        from: ChessPosition,
        to: ChessPosition,
        step: LessonStep,
        state: GameState
    ) -> String {
        if isStraight(from, to) || isDiagonal(from, to) {
            return "Knights don’t slide. They jump in an L: two squares, then one to the side."
        }

        if isKnightLeap(from, to), let occupant = state.board.piece(at: to), occupant.color == .white {
            return "That square is occupied by your own piece."
        }

        if case .capture = step.objective, isKnightLeap(from, to) {
            return "Land on the other piece. Knights capture with the same L."
        }

        return "Try an L: two squares one way, then one square to the side."
    }

    static func isStraight(_ a: ChessPosition, _ b: ChessPosition) -> Bool {
        a.file == b.file || a.rank == b.rank
    }

    static func isDiagonal(_ a: ChessPosition, _ b: ChessPosition) -> Bool {
        abs(a.file - b.file) == abs(a.rank - b.rank) && a.file != b.file
    }

    static func isKnightLeap(_ a: ChessPosition, _ b: ChessPosition) -> Bool {
        let files = abs(a.file - b.file)
        let ranks = abs(a.rank - b.rank)
        return (files == 2 && ranks == 1) || (files == 1 && ranks == 2)
    }

    static func squareColor(_ position: ChessPosition) -> String {
        (position.file + position.rank).isMultiple(of: 2) ? "dark" : "light"
    }

    static func isPathBlocked(_ from: ChessPosition, _ to: ChessPosition, on board: ChessBoard) -> Bool {
        squaresBetween(from, to).contains { board.piece(at: $0) != nil }
    }

    static func squaresBetween(_ from: ChessPosition, _ to: ChessPosition) -> [ChessPosition] {
        let fileDelta = to.file - from.file
        let rankDelta = to.rank - from.rank
        let steps = max(abs(fileDelta), abs(rankDelta))
        guard steps > 1 else {
            return []
        }

        let fileStep = fileDelta == 0 ? 0 : fileDelta / abs(fileDelta)
        let rankStep = rankDelta == 0 ? 0 : rankDelta / abs(rankDelta)
        guard fileDelta == 0 || rankDelta == 0 || abs(fileDelta) == abs(rankDelta) else {
            return []
        }

        return (1..<steps).compactMap { from.offsetBy(file: fileStep * $0, rank: rankStep * $0) }
    }
}
