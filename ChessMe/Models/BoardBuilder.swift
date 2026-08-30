import Foundation

enum BoardBuilder {
    static func square(_ algebraic: String) -> ChessPosition {
        guard let position = ChessPosition(algebraic: algebraic) else {
            preconditionFailure("Invalid square \(algebraic)")
        }
        return position
    }

    static func state(
        _ pieces: [String: String],
        sideToMove: ChessPieceColor = .white,
        castlingRights: CastlingRights = [],
        enPassant: String? = nil
    ) -> GameState {
        var pieceMap: [ChessPosition: ChessPiece] = [:]
        for (square, letter) in pieces {
            pieceMap[Self.square(square)] = piece(letter)
        }

        return GameState(
            board: ChessBoard(pieceMap: pieceMap),
            sideToMove: sideToMove,
            castlingRights: castlingRights,
            enPassantSquare: enPassant.flatMap(ChessPosition.init(algebraic:)),
            halfmoveClock: 0,
            fullmoveNumber: 1
        )
    }

    static func piece(_ letter: String) -> ChessPiece {
        guard let character = letter.first else {
            preconditionFailure("Empty piece letter")
        }

        let color: ChessPieceColor = character.isUppercase ? .white : .black
        let type: ChessPieceType
        switch character.lowercased() {
        case "k": type = .king
        case "q": type = .queen
        case "r": type = .rook
        case "b": type = .bishop
        case "n": type = .knight
        case "p": type = .pawn
        default:
            preconditionFailure("Unknown piece letter \(letter)")
        }

        return ChessPiece(type: type, color: color)
    }
}
