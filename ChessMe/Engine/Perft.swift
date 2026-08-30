import Foundation

nonisolated enum ChessPerft {
    static func nodeCount(
        depth: Int,
        from state: GameState,
        engine: ChessEngine = ChessEngine()
    ) -> Int {
        precondition(depth >= 0)

        if depth == 0 {
            return 1
        }

        let moves = engine.legalMoves(in: state)
        if depth == 1 {
            return moves.count
        }

        var nodes = 0
        for move in moves {
            nodes += nodeCount(
                depth: depth - 1,
                from: engine.apply(move, to: state),
                engine: engine
            )
        }
        return nodes
    }

    static func divide(
        depth: Int,
        from state: GameState,
        engine: ChessEngine = ChessEngine()
    ) -> [(move: Move, nodes: Int)] {
        engine.legalMoves(in: state).map { move in
            (
                move,
                nodeCount(
                    depth: depth - 1,
                    from: engine.apply(move, to: state),
                    engine: engine
                )
            )
        }
        .sorted { $0.move.uci < $1.move.uci }
    }
}
