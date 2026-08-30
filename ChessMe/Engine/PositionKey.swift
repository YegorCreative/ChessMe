import Foundation

nonisolated struct PositionOccupant: Hashable, Codable, Sendable {
    let type: ChessPieceType
    let color: ChessPieceColor
}

nonisolated struct PositionKey: Hashable, Codable, Sendable {
    let occupants: [PositionOccupant?]
    let sideToMove: ChessPieceColor
    let castlingRights: CastlingRights
    let enPassantSquare: ChessPosition?

    init(
        occupants: [PositionOccupant?],
        sideToMove: ChessPieceColor,
        castlingRights: CastlingRights,
        enPassantSquare: ChessPosition?
    ) {
        self.occupants = occupants
        self.sideToMove = sideToMove
        self.castlingRights = castlingRights
        self.enPassantSquare = enPassantSquare
    }
}
