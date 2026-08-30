import Foundation

nonisolated struct ChessEngine: Sendable {
    func pseudoLegalMoves(in state: GameState) -> [Move] {
        var moves: [Move] = []
        moves.reserveCapacity(64)

        for index in 0..<ChessPosition.squareCount {
            guard let position = ChessPosition(index: index),
                  let piece = state.board.piece(at: position),
                  piece.color == state.sideToMove
            else {
                continue
            }

            appendMoves(for: piece, from: position, in: state, into: &moves)
        }

        return moves
    }

    func legalMoves(in state: GameState) -> [Move] {
        let opponent = state.sideToMove.nextTurn
        return pseudoLegalMoves(in: state).filter { move in
            isLegal(move, in: state, opponent: opponent)
        }
    }

    func legalMoves(from position: ChessPosition, in state: GameState) -> [Move] {
        legalMoves(in: state).filter { $0.from == position }
    }

    func isLegal(_ move: Move, in state: GameState) -> Bool {
        isLegal(move, in: state, opponent: state.sideToMove.nextTurn)
    }

    func isSquareAttacked(
        _ position: ChessPosition,
        by attacker: ChessPieceColor,
        on board: ChessBoard
    ) -> Bool {
        let pawnRankDelta = attacker == .white ? -1 : 1
        for fileDelta in [-1, 1] {
            if let origin = position.offsetBy(file: fileDelta, rank: pawnRankDelta),
               let piece = board.piece(at: origin),
               piece.color == attacker,
               piece.type == .pawn
            {
                return true
            }
        }

        for delta in Self.knightDeltas {
            if let origin = position.offsetBy(file: delta.file, rank: delta.rank),
               let piece = board.piece(at: origin),
               piece.color == attacker,
               piece.type == .knight
            {
                return true
            }
        }

        for delta in Self.kingDeltas {
            if let origin = position.offsetBy(file: delta.file, rank: delta.rank),
               let piece = board.piece(at: origin),
               piece.color == attacker,
               piece.type == .king
            {
                return true
            }
        }

        if hasSlidingAttack(
            from: position,
            directions: Self.bishopDirections,
            on: board,
            attacker: attacker,
            types: [.bishop, .queen]
        ) {
            return true
        }

        return hasSlidingAttack(
            from: position,
            directions: Self.rookDirections,
            on: board,
            attacker: attacker,
            types: [.rook, .queen]
        )
    }

    func isInCheck(_ color: ChessPieceColor, in state: GameState) -> Bool {
        guard let kingPosition = state.board.kingPosition(of: color) else {
            return false
        }

        return isSquareAttacked(kingPosition, by: color.nextTurn, on: state.board)
    }

    func isCheckmate(_ state: GameState) -> Bool {
        legalMoves(in: state).isEmpty && isInCheck(state.sideToMove, in: state)
    }

    func isStalemate(_ state: GameState) -> Bool {
        legalMoves(in: state).isEmpty && !isInCheck(state.sideToMove, in: state)
    }

    func apply(_ move: Move, to state: GameState) -> GameState {
        var board = state.board
        guard let movingPiece = board.piece(at: move.from) else {
            return state
        }

        if move.isEnPassant {
            let capturedRank = movingPiece.color == .white ? move.to.rank - 1 : move.to.rank + 1
            board.setPiece(nil, at: ChessPosition(file: move.to.file, rank: capturedRank))
        }

        board.setPiece(nil, at: move.from)

        if let promotionType = move.promotion {
            board.setPiece(movingPiece.promoted(to: promotionType), at: move.to)
        } else {
            board.setPiece(movingPiece, at: move.to)
        }

        if move.flags.contains(.castleKingside) {
            let rank = movingPiece.color == .white ? 0 : 7
            board.movePiece(
                from: ChessPosition(file: 7, rank: rank),
                to: ChessPosition(file: 5, rank: rank)
            )
        } else if move.flags.contains(.castleQueenside) {
            let rank = movingPiece.color == .white ? 0 : 7
            board.movePiece(
                from: ChessPosition(file: 0, rank: rank),
                to: ChessPosition(file: 3, rank: rank)
            )
        }

        let capturedOnDestination = state.board.piece(at: move.to)
        let isCapture = move.isCapture || capturedOnDestination != nil
        let halfmoveClock = (movingPiece.type == .pawn || isCapture) ? 0 : state.halfmoveClock + 1
        let fullmoveNumber = movingPiece.color == .black ? state.fullmoveNumber + 1 : state.fullmoveNumber
        let enPassantSquare: ChessPosition? = move.isDoublePawnPush
            ? ChessPosition(file: move.from.file, rank: (move.from.rank + move.to.rank) / 2)
            : nil

        return GameState(
            board: board,
            sideToMove: state.sideToMove.nextTurn,
            castlingRights: updatedCastlingRights(
                from: state.castlingRights,
                move: move,
                movingPiece: movingPiece,
                capturedPiece: capturedOnDestination
            ),
            enPassantSquare: enPassantSquare,
            halfmoveClock: halfmoveClock,
            fullmoveNumber: fullmoveNumber
        )
    }

    private func isLegal(_ move: Move, in state: GameState, opponent: ChessPieceColor) -> Bool {
        if move.isCastling {
            if isInCheck(state.sideToMove, in: state) {
                return false
            }

            let throughFile = move.flags.contains(.castleKingside) ? 5 : 3
            let throughSquare = ChessPosition(file: throughFile, rank: move.from.rank)
            if isSquareAttacked(throughSquare, by: opponent, on: state.board) {
                return false
            }
        }

        let nextState = apply(move, to: state)
        return !isInCheck(state.sideToMove, in: nextState)
    }

    private func appendMoves(
        for piece: ChessPiece,
        from position: ChessPosition,
        in state: GameState,
        into moves: inout [Move]
    ) {
        switch piece.type {
        case .pawn:
            appendPawnMoves(for: piece, from: position, in: state, into: &moves)
        case .knight:
            appendStepperMoves(
                from: position,
                color: piece.color,
                deltas: Self.knightDeltas,
                board: state.board,
                into: &moves
            )
        case .bishop:
            appendSlidingMoves(
                from: position,
                color: piece.color,
                directions: Self.bishopDirections,
                board: state.board,
                into: &moves
            )
        case .rook:
            appendSlidingMoves(
                from: position,
                color: piece.color,
                directions: Self.rookDirections,
                board: state.board,
                into: &moves
            )
        case .queen:
            appendSlidingMoves(
                from: position,
                color: piece.color,
                directions: Self.queenDirections,
                board: state.board,
                into: &moves
            )
        case .king:
            appendStepperMoves(
                from: position,
                color: piece.color,
                deltas: Self.kingDeltas,
                board: state.board,
                into: &moves
            )
            appendCastlingMoves(for: piece, from: position, in: state, into: &moves)
        }
    }

    private func appendPawnMoves(
        for piece: ChessPiece,
        from position: ChessPosition,
        in state: GameState,
        into moves: inout [Move]
    ) {
        let direction = piece.color == .white ? 1 : -1
        let startRank = piece.color == .white ? 1 : 6
        let promotionRank = piece.color == .white ? 7 : 0

        if let singlePush = position.offsetBy(file: 0, rank: direction),
           state.board.piece(at: singlePush) == nil
        {
            appendPawnArrival(from: position, to: singlePush, promotionRank: promotionRank, flags: [], into: &moves)

            if position.rank == startRank,
               let doublePush = position.offsetBy(file: 0, rank: 2 * direction),
               state.board.piece(at: doublePush) == nil
            {
                moves.append(Move(from: position, to: doublePush, flags: .doublePawnPush))
            }
        }

        for fileDelta in [-1, 1] {
            guard let captureSquare = position.offsetBy(file: fileDelta, rank: direction) else {
                continue
            }

            if let target = state.board.piece(at: captureSquare),
               target.color != piece.color
            {
                appendPawnArrival(
                    from: position,
                    to: captureSquare,
                    promotionRank: promotionRank,
                    flags: .capture,
                    into: &moves
                )
            } else if let enPassantSquare = state.enPassantSquare,
                      captureSquare == enPassantSquare
            {
                moves.append(Move(from: position, to: captureSquare, flags: .enPassant))
            }
        }
    }

    private func appendPawnArrival(
        from source: ChessPosition,
        to destination: ChessPosition,
        promotionRank: Int,
        flags: MoveFlags,
        into moves: inout [Move]
    ) {
        if destination.rank == promotionRank {
            for promotionType in ChessPieceType.promotionTypes {
                moves.append(Move(from: source, to: destination, promotion: promotionType, flags: flags))
            }
        } else {
            moves.append(Move(from: source, to: destination, flags: flags))
        }
    }

    private func appendStepperMoves(
        from origin: ChessPosition,
        color: ChessPieceColor,
        deltas: [(file: Int, rank: Int)],
        board: ChessBoard,
        into moves: inout [Move]
    ) {
        for delta in deltas {
            guard let destination = origin.offsetBy(file: delta.file, rank: delta.rank) else {
                continue
            }

            if let occupant = board.piece(at: destination) {
                if occupant.color != color {
                    moves.append(Move(from: origin, to: destination, flags: .capture))
                }
                continue
            }

            moves.append(Move(from: origin, to: destination))
        }
    }

    private func appendSlidingMoves(
        from origin: ChessPosition,
        color: ChessPieceColor,
        directions: [(file: Int, rank: Int)],
        board: ChessBoard,
        into moves: inout [Move]
    ) {
        for direction in directions {
            var current = origin.offsetBy(file: direction.file, rank: direction.rank)
            while let destination = current {
                if let occupant = board.piece(at: destination) {
                    if occupant.color != color {
                        moves.append(Move(from: origin, to: destination, flags: .capture))
                    }
                    break
                }

                moves.append(Move(from: origin, to: destination))
                current = destination.offsetBy(file: direction.file, rank: direction.rank)
            }
        }
    }

    private func appendCastlingMoves(
        for piece: ChessPiece,
        from position: ChessPosition,
        in state: GameState,
        into moves: inout [Move]
    ) {
        let homeRank = piece.color == .white ? 0 : 7
        guard position == ChessPosition(file: 4, rank: homeRank) else {
            return
        }

        if state.castlingRights.contains(.kingside(for: piece.color)) {
            let fSquare = ChessPosition(file: 5, rank: homeRank)
            let gSquare = ChessPosition(file: 6, rank: homeRank)
            let rookSquare = ChessPosition(file: 7, rank: homeRank)
            if state.board.piece(at: fSquare) == nil,
               state.board.piece(at: gSquare) == nil,
               let rook = state.board.piece(at: rookSquare),
               rook.type == .rook,
               rook.color == piece.color
            {
                moves.append(Move(from: position, to: gSquare, flags: .castleKingside))
            }
        }

        if state.castlingRights.contains(.queenside(for: piece.color)) {
            let bSquare = ChessPosition(file: 1, rank: homeRank)
            let cSquare = ChessPosition(file: 2, rank: homeRank)
            let dSquare = ChessPosition(file: 3, rank: homeRank)
            let rookSquare = ChessPosition(file: 0, rank: homeRank)
            if state.board.piece(at: bSquare) == nil,
               state.board.piece(at: cSquare) == nil,
               state.board.piece(at: dSquare) == nil,
               let rook = state.board.piece(at: rookSquare),
               rook.type == .rook,
               rook.color == piece.color
            {
                moves.append(Move(from: position, to: cSquare, flags: .castleQueenside))
            }
        }
    }

    private func hasSlidingAttack(
        from origin: ChessPosition,
        directions: [(file: Int, rank: Int)],
        on board: ChessBoard,
        attacker: ChessPieceColor,
        types: Set<ChessPieceType>
    ) -> Bool {
        for direction in directions {
            var current = origin.offsetBy(file: direction.file, rank: direction.rank)
            while let square = current {
                if let piece = board.piece(at: square) {
                    if piece.color == attacker && types.contains(piece.type) {
                        return true
                    }
                    break
                }

                current = square.offsetBy(file: direction.file, rank: direction.rank)
            }
        }

        return false
    }

    private func updatedCastlingRights(
        from rights: CastlingRights,
        move: Move,
        movingPiece: ChessPiece,
        capturedPiece: ChessPiece?
    ) -> CastlingRights {
        var rights = rights

        if movingPiece.type == .king {
            rights.remove(movingPiece.color == .white ? .white : .black)
        }

        if movingPiece.type == .rook {
            rights.remove(rookRight(for: move.from))
        }

        if capturedPiece?.type == .rook {
            rights.remove(rookRight(for: move.to))
        }

        if move.isEnPassant {
            let capturedRank = movingPiece.color == .white ? move.to.rank - 1 : move.to.rank + 1
            rights.remove(rookRight(for: ChessPosition(file: move.to.file, rank: capturedRank)))
        }

        return rights
    }

    private func rookRight(for position: ChessPosition) -> CastlingRights {
        switch (position.file, position.rank) {
        case (0, 0):
            return .whiteQueenside
        case (7, 0):
            return .whiteKingside
        case (0, 7):
            return .blackQueenside
        case (7, 7):
            return .blackKingside
        default:
            return []
        }
    }

    private static let knightDeltas: [(file: Int, rank: Int)] = [
        (1, 2), (2, 1), (-1, 2), (-2, 1),
        (1, -2), (2, -1), (-1, -2), (-2, -1),
    ]

    private static let kingDeltas: [(file: Int, rank: Int)] = [
        (1, 0), (-1, 0), (0, 1), (0, -1),
        (1, 1), (1, -1), (-1, 1), (-1, -1),
    ]

    private static let bishopDirections: [(file: Int, rank: Int)] = [
        (1, 1), (1, -1), (-1, 1), (-1, -1),
    ]

    private static let rookDirections: [(file: Int, rank: Int)] = [
        (1, 0), (-1, 0), (0, 1), (0, -1),
    ]

    private static let queenDirections: [(file: Int, rank: Int)] = [
        (1, 0), (-1, 0), (0, 1), (0, -1),
        (1, 1), (1, -1), (-1, 1), (-1, -1),
    ]
}
