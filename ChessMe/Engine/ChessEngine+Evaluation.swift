import Foundation

nonisolated extension ChessEngine {
    /// Fifty full moves without a capture or pawn move. ChessMe treats this as an
    /// automatic draw at 100 half-moves so local pass-and-play does not require a claim.
    static let fiftyMoveHalfmoveThreshold = 100

    func positionKey(for state: GameState) -> PositionKey {
        let legalEnPassantSquare: ChessPosition?
        if let enPassantSquare = state.enPassantSquare,
           legalMoves(in: state).contains(where: { $0.isEnPassant && $0.to == enPassantSquare })
        {
            legalEnPassantSquare = enPassantSquare
        } else {
            legalEnPassantSquare = nil
        }

        return PositionKey(
            occupants: state.board.occupants(),
            sideToMove: state.sideToMove,
            castlingRights: state.castlingRights,
            enPassantSquare: legalEnPassantSquare
        )
    }

    func isInsufficientMaterial(in state: GameState) -> Bool {
        var whiteBishops: [Int] = []
        var blackBishops: [Int] = []
        var whiteKnights = 0
        var blackKnights = 0
        var hasPawnOrMajor = false

        state.board.forEachPiece { position, piece in
            switch piece.type {
            case .king:
                break
            case .pawn, .rook, .queen:
                hasPawnOrMajor = true
            case .bishop:
                let squareColor = (position.file + position.rank) % 2
                if piece.color == .white {
                    whiteBishops.append(squareColor)
                } else {
                    blackBishops.append(squareColor)
                }
            case .knight:
                if piece.color == .white {
                    whiteKnights += 1
                } else {
                    blackKnights += 1
                }
            }
        }

        if hasPawnOrMajor {
            return false
        }

        let whiteMinors = whiteBishops.count + whiteKnights
        let blackMinors = blackBishops.count + blackKnights

        if whiteMinors == 0 && blackMinors == 0 {
            return true
        }

        if (whiteMinors == 1 && blackMinors == 0) || (blackMinors == 1 && whiteMinors == 0) {
            return true
        }

        if whiteKnights == 0,
           blackKnights == 0,
           whiteBishops.count == 1,
           blackBishops.count == 1
        {
            return whiteBishops[0] == blackBishops[0]
        }

        return false
    }

    func status(of state: GameState, repetitionCount: Int) -> GameStatus {
        let moves = legalMoves(in: state)
        let inCheck = isInCheck(state.sideToMove, in: state)

        if moves.isEmpty {
            return inCheck ? .checkmate(winner: state.sideToMove.nextTurn) : .stalemate
        }

        if isInsufficientMaterial(in: state) {
            return .drawByInsufficientMaterial
        }

        if state.halfmoveClock >= Self.fiftyMoveHalfmoveThreshold {
            return .drawByFiftyMoveRule
        }

        if repetitionCount >= 3 {
            return .drawByThreefoldRepetition
        }

        return inCheck ? .check : .active
    }

    func move(
        from: ChessPosition,
        to: ChessPosition,
        promotion: ChessPieceType? = nil,
        on state: GameState
    ) -> Move? {
        legalMoves(from: from, in: state).first { candidate in
            candidate.to == to && candidate.promotion == promotion
        }
    }
}
