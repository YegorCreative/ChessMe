import Foundation

nonisolated struct CastlingRights: OptionSet, Hashable, Codable, Sendable {
    let rawValue: Int

    static let whiteKingside = CastlingRights(rawValue: 1 << 0)
    static let whiteQueenside = CastlingRights(rawValue: 1 << 1)
    static let blackKingside = CastlingRights(rawValue: 1 << 2)
    static let blackQueenside = CastlingRights(rawValue: 1 << 3)

    static let white: CastlingRights = [.whiteKingside, .whiteQueenside]
    static let black: CastlingRights = [.blackKingside, .blackQueenside]
    static let all: CastlingRights = [.white, .black]

    static func kingside(for color: ChessPieceColor) -> CastlingRights {
        color == .white ? .whiteKingside : .blackKingside
    }

    static func queenside(for color: ChessPieceColor) -> CastlingRights {
        color == .white ? .whiteQueenside : .blackQueenside
    }
}

nonisolated struct GameState: Hashable, Codable, Sendable {
    var board: ChessBoard
    var sideToMove: ChessPieceColor
    var castlingRights: CastlingRights
    var enPassantSquare: ChessPosition?
    var halfmoveClock: Int
    var fullmoveNumber: Int

    init(
        board: ChessBoard = .standardSetup(),
        sideToMove: ChessPieceColor = .white,
        castlingRights: CastlingRights = .all,
        enPassantSquare: ChessPosition? = nil,
        halfmoveClock: Int = 0,
        fullmoveNumber: Int = 1
    ) {
        self.board = board
        self.sideToMove = sideToMove
        self.castlingRights = castlingRights
        self.enPassantSquare = enPassantSquare
        self.halfmoveClock = halfmoveClock
        self.fullmoveNumber = fullmoveNumber
    }

    static let standard = GameState()
}
