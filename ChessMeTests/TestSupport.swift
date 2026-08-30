import Foundation
import Testing
@testable import ChessMe

enum TestPosition {
    static func square(_ algebraic: String) -> ChessPosition {
        guard let position = ChessPosition(algebraic: algebraic) else {
            fatalError("Invalid square \(algebraic)")
        }
        return position
    }

    static func state(
        _ pieces: [String: String],
        sideToMove: ChessPieceColor = .white,
        castlingRights: CastlingRights = [],
        enPassant: String? = nil,
        halfmoveClock: Int = 0,
        fullmoveNumber: Int = 1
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
            halfmoveClock: halfmoveClock,
            fullmoveNumber: fullmoveNumber
        )
    }

    static func piece(_ letter: String) -> ChessPiece {
        guard let character = letter.first else {
            fatalError("Empty piece letter")
        }

        let color: ChessPieceColor = character.isUppercase ? .white : .black
        let type: ChessPieceType
        switch character.lowercased() {
        case "k":
            type = .king
        case "q":
            type = .queen
        case "r":
            type = .rook
        case "b":
            type = .bishop
        case "n":
            type = .knight
        case "p":
            type = .pawn
        default:
            fatalError("Unknown piece letter \(letter)")
        }

        return ChessPiece(type: type, color: color)
    }
}

extension ChessGame {
    mutating func play(
        _ from: String,
        _ to: String,
        promotion: ChessPieceType? = nil,
        engine: ChessEngine = ChessEngine()
    ) {
        guard let move = engine.move(
            from: TestPosition.square(from),
            to: TestPosition.square(to),
            promotion: promotion,
            on: state
        ) else {
            Issue.record("Illegal test move \(from)\(to)")
            return
        }

        play(move, using: engine)
    }
}

extension [Move] {
    func destinations(from algebraic: String) -> Set<String> {
        let origin = TestPosition.square(algebraic)
        return Set(filter { $0.from == origin }.map(\.to.algebraic))
    }

    func containsMove(
        from: String,
        to: String,
        promotion: ChessPieceType? = nil
    ) -> Bool {
        contains { move in
            move.from.algebraic == from
                && move.to.algebraic == to
                && move.promotion == promotion
        }
    }
}
