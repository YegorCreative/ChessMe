import Foundation

nonisolated extension ChessEngine {
    func san(for move: Move, in state: GameState) -> String {
        guard let piece = state.board.piece(at: move.from) else {
            return move.uci
        }

        let notation: String
        if move.flags.contains(.castleKingside) {
            notation = "O-O"
        } else if move.flags.contains(.castleQueenside) {
            notation = "O-O-O"
        } else if piece.type == .pawn {
            notation = pawnSAN(for: move)
        } else {
            notation = pieceSAN(for: move, piece: piece, in: state)
        }

        return notation + checkSuffix(for: move, in: state)
    }

    private func pawnSAN(for move: Move) -> String {
        var text = ""
        if move.isCapture {
            text += move.from.fileLetter
            text += "x"
        }
        text += move.to.algebraic
        if let promotion = move.promotion {
            text += "="
            text += promotion.sanLetter
        }
        return text
    }

    private func pieceSAN(for move: Move, piece: ChessPiece, in state: GameState) -> String {
        var text = piece.type.sanLetter
        text += disambiguation(for: move, piece: piece, in: state)
        if move.isCapture {
            text += "x"
        }
        text += move.to.algebraic
        return text
    }

    private func disambiguation(for move: Move, piece: ChessPiece, in state: GameState) -> String {
        let others = legalMoves(in: state).filter { candidate in
            candidate.from != move.from
                && candidate.to == move.to
                && candidate.promotion == move.promotion
                && state.board.piece(at: candidate.from)?.type == piece.type
                && state.board.piece(at: candidate.from)?.color == piece.color
        }

        guard !others.isEmpty else {
            return ""
        }

        let fileIsUnique = others.allSatisfy { $0.from.file != move.from.file }
        let rankIsUnique = others.allSatisfy { $0.from.rank != move.from.rank }

        if fileIsUnique {
            return move.from.fileLetter
        }
        if rankIsUnique {
            return move.from.rankLabel
        }
        return move.from.algebraic
    }

    private func checkSuffix(for move: Move, in state: GameState) -> String {
        let nextState = apply(move, to: state)
        if isCheckmate(nextState) {
            return "#"
        }
        if isInCheck(nextState.sideToMove, in: nextState) {
            return "+"
        }
        return ""
    }
}
