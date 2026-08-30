import Foundation

nonisolated struct ChessBoard: Hashable, Codable, Sendable {
    private var squares: [ChessPiece?]

    init() {
        squares = Array(repeating: nil, count: ChessPosition.squareCount)
    }

    init(pieceMap: [ChessPosition: ChessPiece]) {
        self.init()
        for (position, piece) in pieceMap {
            setPiece(piece, at: position)
        }
    }

    static func standardSetup() -> ChessBoard {
        var pieceMap: [ChessPosition: ChessPiece] = [:]
        let backRank: [ChessPieceType] = [
            .rook, .knight, .bishop, .queen,
            .king, .bishop, .knight, .rook,
        ]

        for file in 0..<ChessPosition.boardDimension {
            pieceMap[ChessPosition(file: file, rank: 0)] = ChessPiece(type: backRank[file], color: .white)
            pieceMap[ChessPosition(file: file, rank: 1)] = ChessPiece(type: .pawn, color: .white)
            pieceMap[ChessPosition(file: file, rank: 6)] = ChessPiece(type: .pawn, color: .black)
            pieceMap[ChessPosition(file: file, rank: 7)] = ChessPiece(type: backRank[file], color: .black)
        }

        return ChessBoard(pieceMap: pieceMap)
    }

    var occupiedCount: Int {
        squares.reduce(into: 0) { count, piece in
            if piece != nil {
                count += 1
            }
        }
    }

    func piece(at position: ChessPosition) -> ChessPiece? {
        guard position.isWithinBoard else {
            return nil
        }

        return squares[position.index]
    }

    mutating func setPiece(_ piece: ChessPiece?, at position: ChessPosition) {
        guard position.isWithinBoard else {
            return
        }

        squares[position.index] = piece
    }

    mutating func movePiece(from source: ChessPosition, to destination: ChessPosition) {
        guard source != destination else {
            return
        }

        let piece = piece(at: source)
        setPiece(nil, at: source)
        setPiece(piece, at: destination)
    }

    func pieceMap() -> [ChessPosition: ChessPiece] {
        var map: [ChessPosition: ChessPiece] = [:]
        map.reserveCapacity(occupiedCount)

        for index in 0..<ChessPosition.squareCount {
            guard let piece = squares[index],
                  let position = ChessPosition(index: index)
            else {
                continue
            }

            map[position] = piece
        }

        return map
    }

    func kingPosition(of color: ChessPieceColor) -> ChessPosition? {
        for index in 0..<ChessPosition.squareCount {
            guard let piece = squares[index],
                  piece.type == .king,
                  piece.color == color
            else {
                continue
            }

            return ChessPosition(index: index)
        }

        return nil
    }

    func occupants() -> [PositionOccupant?] {
        squares.map { piece in
            guard let piece else {
                return nil
            }

            return PositionOccupant(type: piece.type, color: piece.color)
        }
    }

    func forEachPiece(_ body: (ChessPosition, ChessPiece) -> Void) {
        for index in 0..<ChessPosition.squareCount {
            guard let piece = squares[index],
                  let position = ChessPosition(index: index)
            else {
                continue
            }

            body(position, piece)
        }
    }
}
