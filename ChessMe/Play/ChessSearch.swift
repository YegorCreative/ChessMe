import Foundation

/// On-device search. Scores are centipawns from the side to move, positive when that side is better.
nonisolated struct ChessSearch: Sendable {
    struct Profile: Sendable {
        let maxDepth: Int
        let timeLimit: Duration
        /// Root moves within this many centipawns of the best line may be chosen.
        /// Zero always plays the best move found.
        let tolerance: Int
    }

    private static let mateScore = 20_000
    private static let pawn = 100
    private static let knight = 320
    private static let bishop = 330
    private static let rook = 500
    private static let queen = 900

    func bestMove(in state: GameState, using engine: ChessEngine, profile: Profile) -> Move? {
        var moves = engine.legalMoves(in: state)
        guard !moves.isEmpty else {
            return nil
        }

        moves.sort { orderingScore($0, in: state) > orderingScore($1, in: state) }

        let deadline = ContinuousClock.now.advanced(by: profile.timeLimit)
        var context = Context(deadline: deadline)
        var best = moves[0]
        var completed: [(move: Move, score: Int)] = []

        for depth in 1...profile.maxDepth {
            if depth > 1, ContinuousClock.now >= deadline {
                break
            }

            let ordered = [best] + moves.filter { $0 != best }
            var depthBest = best
            var depthBestScore = -Self.mateScore
            var depthScores: [(move: Move, score: Int)] = []
            var alpha = -Self.mateScore
            let beta = Self.mateScore
            var failed = false

            for move in ordered {
                let next = engine.apply(move, to: state)
                let score = -negamax(
                    next,
                    depth: depth - 1,
                    ply: 1,
                    alpha: -beta,
                    beta: -alpha,
                    engine: engine,
                    context: &context
                )
                if context.aborted {
                    failed = true
                    break
                }

                depthScores.append((move, score))
                if score > depthBestScore {
                    depthBestScore = score
                    depthBest = move
                }
                if profile.tolerance == 0 {
                    alpha = max(alpha, score)
                    if alpha >= beta {
                        break
                    }
                }
            }

            if failed {
                break
            }

            best = depthBest
            completed = depthScores
        }

        guard let bestScore = completed.first(where: { $0.move == best })?.score else {
            return best
        }

        let choices = completed
            .filter { bestScore - $0.score <= profile.tolerance }
            .map(\.move)
        guard profile.tolerance > 0, choices.count > 1 else {
            return best
        }
        return choices.randomElement() ?? best
    }

    /// Centipawns for White. Used when deciding whether the computer should accept a draw.
    func whiteCentipawns(in state: GameState) -> Int {
        var score = 0
        let endgame = isEndgame(state.board)
        state.board.forEachPiece { position, piece in
            let value = Self.material(piece.type) + placement(piece, at: position, endgame: endgame)
            score += piece.color == .white ? value : -value
        }
        return score
    }

    private struct Context {
        var nodes = 0
        var aborted = false
        let deadline: ContinuousClock.Instant
    }

    private func negamax(
        _ state: GameState,
        depth: Int,
        ply: Int,
        alpha: Int,
        beta: Int,
        engine: ChessEngine,
        context: inout Context
    ) -> Int {
        if tick(&context) {
            return 0
        }

        if state.halfmoveClock >= ChessEngine.fiftyMoveHalfmoveThreshold {
            return 0
        }

        if depth == 0 {
            return quiesce(
                state,
                ply: ply,
                alpha: alpha,
                beta: beta,
                engine: engine,
                context: &context,
                quietPlies: 0
            )
        }

        let moves = engine.legalMoves(in: state).sorted {
            orderingScore($0, in: state) > orderingScore($1, in: state)
        }
        if moves.isEmpty {
            return engine.isInCheck(state.sideToMove, in: state) ? (-Self.mateScore + ply) : 0
        }

        var alpha = alpha
        var best = -Self.mateScore
        for move in moves {
            let next = engine.apply(move, to: state)
            let score = -negamax(
                next,
                depth: depth - 1,
                ply: ply + 1,
                alpha: -beta,
                beta: -alpha,
                engine: engine,
                context: &context
            )
            if context.aborted {
                return 0
            }
            if score > best {
                best = score
            }
            if score > alpha {
                alpha = score
            }
            if alpha >= beta {
                break
            }
        }
        return best
    }

    private func quiesce(
        _ state: GameState,
        ply: Int,
        alpha: Int,
        beta: Int,
        engine: ChessEngine,
        context: inout Context,
        quietPlies: Int
    ) -> Int {
        if tick(&context) {
            return 0
        }

        let stand = evaluate(state)
        if stand >= beta {
            return beta
        }

        var alpha = max(alpha, stand)
        if quietPlies >= 4 {
            return stand
        }

        let tactical = engine.legalMoves(in: state)
            .filter { $0.isCapture || $0.isPromotion }
            .sorted { orderingScore($0, in: state) > orderingScore($1, in: state) }
        if tactical.isEmpty {
            return stand
        }

        for move in tactical {
            let next = engine.apply(move, to: state)
            let score = -quiesce(
                next,
                ply: ply + 1,
                alpha: -beta,
                beta: -alpha,
                engine: engine,
                context: &context,
                quietPlies: quietPlies + 1
            )
            if context.aborted {
                return 0
            }
            if score >= beta {
                return beta
            }
            if score > alpha {
                alpha = score
            }
        }
        return alpha
    }

    private func evaluate(_ state: GameState) -> Int {
        let white = whiteCentipawns(in: state)
        return state.sideToMove == .white ? white : -white
    }

    private func tick(_ context: inout Context) -> Bool {
        if context.aborted {
            return true
        }
        context.nodes += 1
        if context.nodes & 1023 == 0, ContinuousClock.now >= context.deadline {
            context.aborted = true
            return true
        }
        return false
    }

    private func orderingScore(_ move: Move, in state: GameState) -> Int {
        var score = 0
        if move.promotion == .queen {
            score += 900
        } else if move.isPromotion {
            score += 300
        }
        if move.isCapture {
            let victim = move.isEnPassant ? Self.pawn : victimValue(at: move.to, in: state)
            let attacker = state.board.piece(at: move.from).map { Self.material($0.type) } ?? 0
            score += 1_000 + victim * 10 - attacker
        }
        return score
    }

    private func victimValue(at position: ChessPosition, in state: GameState) -> Int {
        guard let piece = state.board.piece(at: position) else {
            return 0
        }
        return Self.material(piece.type)
    }

    private func isEndgame(_ board: ChessBoard) -> Bool {
        var material = 0
        board.forEachPiece { _, piece in
            if piece.type != .king {
                material += Self.material(piece.type)
            }
        }
        return material < 2_400
    }

    private func placement(_ piece: ChessPiece, at position: ChessPosition, endgame: Bool) -> Int {
        let table = Self.table(for: piece.type, endgame: endgame)
        let index = piece.color == .white
            ? position.index
            : (7 - position.rank) * 8 + position.file
        return table[index]
    }

    private static func material(_ type: ChessPieceType) -> Int {
        switch type {
        case .pawn: return pawn
        case .knight: return knight
        case .bishop: return bishop
        case .rook: return rook
        case .queen: return queen
        case .king: return 0
        }
    }

    private static func table(for type: ChessPieceType, endgame: Bool) -> [Int] {
        switch type {
        case .pawn: return pawnTable
        case .knight: return knightTable
        case .bishop: return bishopTable
        case .rook: return rookTable
        case .queen: return queenTable
        case .king: return endgame ? kingEndgameTable : kingMiddlegameTable
        }
    }

    // Rank 1 is index 0. Values are from White's point of view.
    private static let pawnTable: [Int] = [
        0, 0, 0, 0, 0, 0, 0, 0,
        6, 8, 8, -4, -4, 8, 8, 6,
        4, -4, -8, 0, 0, -8, -4, 4,
        2, 0, 0, 16, 16, 0, 0, 2,
        6, 6, 10, 20, 20, 10, 6, 6,
        12, 12, 16, 24, 24, 16, 12, 12,
        40, 40, 40, 40, 40, 40, 40, 40,
        0, 0, 0, 0, 0, 0, 0, 0,
    ]

    private static let knightTable: [Int] = [
        -20, -12, -8, -8, -8, -8, -12, -20,
        -12, -4, 0, 0, 0, 0, -4, -12,
        -8, 0, 6, 8, 8, 6, 0, -8,
        -8, 2, 8, 10, 10, 8, 2, -8,
        -8, 0, 8, 10, 10, 8, 0, -8,
        -8, 2, 6, 8, 8, 6, 2, -8,
        -12, -4, 0, 2, 2, 0, -4, -12,
        -20, -12, -8, -8, -8, -8, -12, -20,
    ]

    private static let bishopTable: [Int] = [
        -8, -4, -4, -4, -4, -4, -4, -8,
        -4, 2, 0, 0, 0, 0, 2, -4,
        -4, 4, 4, 4, 4, 4, 4, -4,
        -4, 0, 6, 6, 6, 6, 0, -4,
        -4, 2, 4, 6, 6, 4, 2, -4,
        -4, 0, 4, 4, 4, 4, 0, -4,
        -4, 2, 0, 0, 0, 0, 2, -4,
        -8, -4, -4, -4, -4, -4, -4, -8,
    ]

    private static let rookTable: [Int] = [
        0, 0, 2, 4, 4, 2, 0, 0,
        -2, 0, 0, 0, 0, 0, 0, -2,
        -2, 0, 0, 0, 0, 0, 0, -2,
        -2, 0, 0, 0, 0, 0, 0, -2,
        -2, 0, 0, 0, 0, 0, 0, -2,
        -2, 0, 0, 0, 0, 0, 0, -2,
        2, 4, 4, 4, 4, 4, 4, 2,
        0, 0, 2, 4, 4, 2, 0, 0,
    ]

    private static let queenTable: [Int] = [
        -8, -4, -4, -2, -2, -4, -4, -8,
        -4, 0, 0, 0, 0, 0, 0, -4,
        -4, 0, 2, 2, 2, 2, 0, -4,
        -2, 0, 2, 2, 2, 2, 0, -2,
        0, 0, 2, 2, 2, 2, 0, -2,
        -4, 2, 2, 2, 2, 2, 0, -4,
        -4, 0, 2, 0, 0, 0, 0, -4,
        -8, -4, -4, -2, -2, -4, -4, -8,
    ]

    private static let kingMiddlegameTable: [Int] = [
        8, 12, 4, 0, 0, 4, 12, 10,
        6, 6, 0, -4, -4, 0, 6, 6,
        -8, -12, -12, -12, -12, -12, -12, -8,
        -12, -16, -16, -20, -20, -16, -16, -12,
        -16, -20, -20, -24, -24, -20, -20, -16,
        -16, -20, -20, -24, -24, -20, -20, -16,
        -16, -20, -20, -24, -24, -20, -20, -16,
        -16, -20, -20, -24, -24, -20, -20, -16,
    ]

    private static let kingEndgameTable: [Int] = [
        -20, -12, -8, -8, -8, -8, -12, -20,
        -12, -4, 0, 0, 0, 0, -4, -12,
        -8, 0, 8, 8, 8, 8, 0, -8,
        -8, 0, 8, 12, 12, 8, 0, -8,
        -8, 0, 8, 12, 12, 8, 0, -8,
        -8, 0, 8, 8, 8, 8, 0, -8,
        -12, -4, 0, 0, 0, 0, -4, -12,
        -20, -12, -8, -8, -8, -8, -12, -20,
    ]
}
