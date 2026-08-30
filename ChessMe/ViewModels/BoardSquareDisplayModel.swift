import Foundation

enum BoardOrientation: Equatable {
    case whiteAtBottom
    case blackAtBottom
}

struct PlacedPiece: Identifiable, Equatable {
    let id: UUID
    let type: ChessPieceType
    let color: ChessPieceColor
    let position: ChessPosition
}

struct BoardSquareDisplayModel: Identifiable, Hashable {
    let position: ChessPosition
    let file: Int
    let rank: Int
    let isLightSquare: Bool
    let piece: ChessPiece?
    let isSelected: Bool
    let isLastMove: Bool
    let isLegalDestination: Bool
    let isCaptureDestination: Bool
    let isCheckedKing: Bool
    let isGuideHighlight: Bool

    var id: ChessPosition {
        position
    }

    var accessibilityLabel: String {
        let square = position.algebraic
        let occupant: String
        if let piece {
            occupant = "\(piece.color.rawValue) \(piece.type.rawValue)"
        } else {
            occupant = "empty"
        }

        var extras: [String] = []
        if isSelected { extras.append("selected") }
        if isCheckedKing { extras.append("in check") }
        if isLegalDestination { extras.append("legal move") }
        if isCaptureDestination { extras.append("legal capture") }
        if isGuideHighlight { extras.append("highlighted") }
        if extras.isEmpty {
            return "\(square), \(occupant)"
        }
        return "\(square), \(occupant), \(extras.joined(separator: ", "))"
    }

    init(
        position: ChessPosition,
        piece: ChessPiece? = nil,
        isSelected: Bool = false,
        isLastMove: Bool = false,
        isLegalDestination: Bool = false,
        isCaptureDestination: Bool = false,
        isCheckedKing: Bool = false,
        isGuideHighlight: Bool = false
    ) {
        self.position = position
        self.file = position.file
        self.rank = position.rank
        // a1 is dark in standard chess and in the ChessMe table icon.
        self.isLightSquare = !(position.file + position.rank).isMultiple(of: 2)
        self.piece = piece
        self.isSelected = isSelected
        self.isLastMove = isLastMove
        self.isLegalDestination = isLegalDestination
        self.isCaptureDestination = isCaptureDestination
        self.isCheckedKing = isCheckedKing
        self.isGuideHighlight = isGuideHighlight
    }

    init(
        square: ChessBoardSquare,
        isSelected: Bool = false,
        isLastMove: Bool = false,
        isLegalDestination: Bool = false,
        isCaptureDestination: Bool = false,
        isCheckedKing: Bool = false,
        isGuideHighlight: Bool = false
    ) {
        self.init(
            position: square.position,
            piece: square.piece,
            isSelected: isSelected,
            isLastMove: isLastMove,
            isLegalDestination: isLegalDestination,
            isCaptureDestination: isCaptureDestination,
            isCheckedKing: isCheckedKing,
            isGuideHighlight: isGuideHighlight
        )
    }

    static func emptyBoard() -> [BoardSquareDisplayModel] {
        ChessPosition.allBoardPositions.map { position in
            BoardSquareDisplayModel(position: position)
        }
    }
}
