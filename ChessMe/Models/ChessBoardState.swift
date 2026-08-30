import Foundation

nonisolated struct ChessBoardSquare: Identifiable, Hashable, Sendable {
    let position: ChessPosition
    var piece: ChessPiece?

    var id: ChessPosition {
        position
    }
}

nonisolated struct ChessBoardState: Hashable, Sendable {
    private(set) var board: ChessBoard

    init() {
        self.init(board: ChessBoard())
    }

    init(board: ChessBoard) {
        self.board = board
    }

    init(pieceMap: [ChessPosition: ChessPiece]) {
        self.init(board: ChessBoard(pieceMap: pieceMap))
    }

    static func standardSetup() -> ChessBoardState {
        ChessBoardState(board: .standardSetup())
    }

    var squares: [ChessBoardSquare] {
        ChessPosition.allBoardPositions.map { position in
            ChessBoardSquare(position: position, piece: board.piece(at: position))
        }
    }

    var squareCount: Int {
        ChessPosition.squareCount
    }

    var occupiedSquareCount: Int {
        board.occupiedCount
    }

    func square(at position: ChessPosition) -> ChessBoardSquare? {
        guard position.isWithinBoard else {
            return nil
        }

        return ChessBoardSquare(position: position, piece: board.piece(at: position))
    }

    func piece(at position: ChessPosition) -> ChessPiece? {
        board.piece(at: position)
    }

    func pieceMap() -> [ChessPosition: ChessPiece] {
        board.pieceMap()
    }
}
