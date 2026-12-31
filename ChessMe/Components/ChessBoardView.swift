import SwiftUI

struct ChessBoardView: View {
    let orientation: BoardOrientation
    let displaySquares: [BoardSquareDisplayModel]
    let pieces: [PlacedPiece]
    let onSquareTap: (ChessPosition) -> Void
    let onDragSelect: (ChessPosition) -> Void
    let onDrop: (ChessPosition, ChessPosition) -> BoardInteractionResult
    let onIllegal: () -> Void

    @Environment(\.chessReduceMotion) private var reduceMotion
    @Environment(\.showBoardCoordinates) private var showCoordinates
    @Environment(\.colorScheme) private var environmentScheme
    @Environment(\.chessSystemScheme) private var systemScheme
    private var colorScheme: ColorScheme { systemScheme ?? environmentScheme }
    @Environment(\.boardTheme) private var boardTheme
    @State private var dragging: DragState?

    private struct DragState {
        let pieceID: UUID
        let origin: ChessPosition
        var translation: CGSize
    }

    init(
        orientation: BoardOrientation = .whiteAtBottom,
        displaySquares: [BoardSquareDisplayModel] = BoardSquareDisplayModel.emptyBoard(),
        pieces: [PlacedPiece] = [],
        onSquareTap: @escaping (ChessPosition) -> Void = { _ in },
        onDragSelect: @escaping (ChessPosition) -> Void = { _ in },
        onDrop: @escaping (ChessPosition, ChessPosition) -> BoardInteractionResult = { _, _ in .ignored },
        onIllegal: @escaping () -> Void = {}
    ) {
        self.orientation = orientation
        self.displaySquares = displaySquares
        self.pieces = pieces
        self.onSquareTap = onSquareTap
        self.onDragSelect = onDragSelect
        self.onDrop = onDrop
        self.onIllegal = onIllegal
    }

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let frameInset = max(side * 0.038, 13)
            let playable = max(side - frameInset * 2, 0)
            let squareSize = playable / 8
            let corner = side * 0.032

            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(ChessTheme.frameFill(for: colorScheme, boardTheme: boardTheme))
                    .overlay {
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .strokeBorder(ChessTheme.frameStroke(for: colorScheme, boardTheme: boardTheme), lineWidth: boardTheme == .filigree ? 1.5 : 0.6)
                    }
                    .overlay(alignment: .leading) {
                        if showCoordinates {
                        VStack(spacing: 0) {
                            Color.clear.frame(height: frameInset)
                            ForEach(displayedRanks, id: \.self) { rank in
                                Text("\(rank + 1)")
                                    .font(.system(size: min(11, frameInset * 0.52), weight: .medium))
                                    .foregroundStyle(ChessTheme.coordinate(for: colorScheme, boardTheme: boardTheme))
                                    .frame(width: frameInset, height: squareSize)
                            }
                            Color.clear.frame(height: frameInset)
                        }
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if showCoordinates {
                        HStack(spacing: 0) {
                            Color.clear.frame(width: frameInset)
                            ForEach(displayedFiles, id: \.self) { file in
                                Text(ChessPosition(file: file, rank: 0).fileLetter)
                                    .font(.system(size: min(11, frameInset * 0.52), weight: .medium))
                                    .foregroundStyle(ChessTheme.coordinate(for: colorScheme, boardTheme: boardTheme))
                                    .frame(width: squareSize, height: frameInset)
                            }
                            Color.clear.frame(width: frameInset)
                        }
                        }
                    }
                    .shadow(color: Color(chessHex: 0x011F27).opacity(0.42), radius: 22, y: 14)

                boardGrid(squareSize: squareSize)
                    .frame(width: playable, height: playable)
                    .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))

                pieceLayer(squareSize: squareSize, playable: playable)
                    .frame(width: playable, height: playable)
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Chess board")
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func boardGrid(squareSize: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(displayedRanks, id: \.self) { rank in
                HStack(spacing: 0) {
                    ForEach(displayedFiles, id: \.self) { file in
                        let position = ChessPosition(file: file, rank: rank)
                        let square = displaySquares.first { $0.position == position }
                            ?? BoardSquareDisplayModel(position: position)

                        BoardSquareView(square: square)
                            .frame(width: squareSize, height: squareSize)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                onSquareTap(position)
                            }
                    }
                }
            }
        }
    }

    private func pieceLayer(squareSize: CGFloat, playable: CGFloat) -> some View {
        ZStack {
            ForEach(pieces) { piece in
                if dragging?.pieceID != piece.id {
                    pieceView(piece, squareSize: squareSize)
                        .position(piecePoint(piece.position, squareSize: squareSize))
                        .transition(.opacity)
                }
            }

            if let dragging,
               let piece = pieces.first(where: { $0.id == dragging.pieceID })
            {
                pieceView(piece, squareSize: squareSize)
                    .position(piecePoint(piece.position, squareSize: squareSize))
                    .offset(dragging.translation)
                    .zIndex(10)
            }
        }
        .animation(pieceAnimation, value: pieces.map(\.position))
    }

    private func pieceView(_ piece: PlacedPiece, squareSize: CGFloat) -> some View {
        ChessPieceView(type: piece.type, color: piece.color)
            .frame(width: squareSize * 0.94, height: squareSize * 0.94)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let distance = hypot(value.translation.width, value.translation.height)
                        guard distance >= 8 else { return }

                        if dragging == nil {
                            onDragSelect(piece.position)
                            dragging = DragState(
                                pieceID: piece.id,
                                origin: piece.position,
                                translation: value.translation
                            )
                        } else if var current = dragging, current.pieceID == piece.id {
                            current.translation = value.translation
                            dragging = current
                        }
                    }
                    .onEnded { value in
                        let translation = value.translation
                        let distance = hypot(translation.width, translation.height)
                        let wasDragging = dragging != nil
                        dragging = nil
                        if wasDragging {
                            finishDrag(from: piece.position, translation: translation, squareSize: squareSize)
                        } else if distance < 8 {
                            onSquareTap(piece.position)
                        }
                    }
            )
    }

    private func finishDrag(from origin: ChessPosition, translation: CGSize, squareSize: CGFloat) {
        let destination = destinationSquare(from: origin, translation: translation, squareSize: squareSize)
        dragging = nil

        guard let destination else {
            onIllegal()
            return
        }

        guard destination != origin else {
            return
        }

        let result = onDrop(origin, destination)
        if result == .illegal {
            onIllegal()
        }
    }

    private func destinationSquare(
        from origin: ChessPosition,
        translation: CGSize,
        squareSize: CGFloat
    ) -> ChessPosition? {
        let fileSteps = Int((translation.width / squareSize).rounded())
        let rankSteps = Int((translation.height / squareSize).rounded())

        let file: Int
        let rank: Int
        switch orientation {
        case .whiteAtBottom:
            file = origin.file + fileSteps
            rank = origin.rank - rankSteps
        case .blackAtBottom:
            file = origin.file - fileSteps
            rank = origin.rank + rankSteps
        }

        let position = ChessPosition(file: file, rank: rank)
        return position.isWithinBoard ? position : nil
    }

    private func piecePoint(_ position: ChessPosition, squareSize: CGFloat) -> CGPoint {
        let fileIndex: Int
        let rankIndex: Int
        switch orientation {
        case .whiteAtBottom:
            fileIndex = position.file
            rankIndex = 7 - position.rank
        case .blackAtBottom:
            fileIndex = 7 - position.file
            rankIndex = position.rank
        }

        return CGPoint(
            x: (CGFloat(fileIndex) + 0.5) * squareSize,
            y: (CGFloat(rankIndex) + 0.5) * squareSize
        )
    }

    private var displayedFiles: [Int] {
        switch orientation {
        case .whiteAtBottom:
            return Array(0..<8)
        case .blackAtBottom:
            return Array((0..<8).reversed())
        }
    }

    private var displayedRanks: [Int] {
        switch orientation {
        case .whiteAtBottom:
            return Array((0..<8).reversed())
        case .blackAtBottom:
            return Array(0..<8)
        }
    }

    private var pieceAnimation: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.2)
    }
}

#Preview("Chess Board") {
    ChessBoardView()
        .frame(width: 360)
        .padding()
        .background(TableAtmosphere())
}
