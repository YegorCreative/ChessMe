import SwiftUI

struct ChessBoardView: View {
    let orientation: BoardOrientation
    let displaySquares: [BoardSquareDisplayModel]
    let pieces: [PlacedPiece]
    let onSquareTap: (ChessPosition) -> Void
    let onDragSelect: (ChessPosition) -> Void
    let onDrop: (ChessPosition, ChessPosition) -> BoardInteractionResult
    let onIllegal: () -> Void
    private var isReadOnly = false

    @Environment(\.chessReduceMotion) private var reduceMotion
    @Environment(\.showBoardCoordinates) private var showCoordinates
    @Environment(\.colorScheme) private var environmentScheme
    @Environment(\.chessSystemScheme) private var systemScheme
    private var colorScheme: ColorScheme { systemScheme ?? environmentScheme }
    @Environment(\.boardTheme) private var boardTheme
    @State private var dragging: DragState?
    /// True once the finger has moved far enough for this touch to count as a drag.
    @State private var dragIsActive = false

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
        onIllegal: @escaping () -> Void = {},
        isReadOnly: Bool = false
    ) {
        self.isReadOnly = isReadOnly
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
            let frameInset = max(side * 0.022, 7)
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
                            .overlay {
                                if showCoordinates {
                                    BoardCoordinateLabels(
                                        square: square,
                                        size: squareSize,
                                        showRank: file == displayedFiles.first,
                                        showFile: rank == displayedRanks.last
                                    )
                                }
                            }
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
                // Keep the piece on its square while it is merely selected (legal-move
                // dots showing). Hide the original only while it is actively being
                // dragged and its drag ghost is on screen.
                pieceView(piece, squareSize: squareSize)
                    .position(piecePoint(piece.position, squareSize: squareSize))
                    .opacity(isHiddenUnderDragGhost(piece) ? 0 : 1)
                    .transition(.opacity)
            }

            if let ghost = dragGhostPiece {
                pieceView(ghost, squareSize: squareSize, isGhost: true)
                    .position(piecePoint(ghost.position, squareSize: squareSize))
                    .offset(dragging?.translation ?? .zero)
                    .zIndex(10)
                    .allowsHitTesting(false)
            }
        }
        .animation(pieceAnimation, value: pieces.map(\.position))
    }

    /// The piece being dragged, only while the drag is active and that piece is still on the board.
    private var dragGhostPiece: PlacedPiece? {
        guard dragIsActive, let dragging else { return nil }
        return pieces.first(where: { $0.id == dragging.pieceID })
    }

    private func isHiddenUnderDragGhost(_ piece: PlacedPiece) -> Bool {
        guard let ghost = dragGhostPiece else { return false }
        return ghost.id == piece.id
    }

    private func pieceView(_ piece: PlacedPiece, squareSize: CGFloat, isGhost: Bool = false) -> some View {
        ChessPieceView(type: piece.type, color: piece.color)
            .frame(width: squareSize * 0.94, height: squareSize * 0.94)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard !isGhost else { return }
                        let distance = hypot(value.translation.width, value.translation.height)
                        guard distance >= 8, !isReadOnly else { return }

                        if dragging == nil {
                            onDragSelect(piece.position)
                            dragging = DragState(
                                pieceID: piece.id,
                                origin: piece.position,
                                translation: value.translation
                            )
                            dragIsActive = true
                        } else if var current = dragging, current.pieceID == piece.id {
                            current.translation = value.translation
                            dragging = current
                            dragIsActive = true
                        }
                    }
                    .onEnded { value in
                        guard !isGhost else { return }
                        let translation = value.translation
                        let distance = hypot(translation.width, translation.height)
                        let wasDragging = dragIsActive && dragging != nil
                        dragging = nil
                        dragIsActive = false
                        guard !isReadOnly else { return }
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
        dragIsActive = false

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

private struct BoardCoordinateLabels: View {
    let square: BoardSquareDisplayModel
    let size: CGFloat
    let showRank: Bool
    let showFile: Bool

    @Environment(\.colorScheme) private var environmentScheme
    @Environment(\.chessSystemScheme) private var systemScheme
    @Environment(\.boardTheme) private var boardTheme
    @Environment(\.chessHighContrast) private var highContrast

    var body: some View {
        if showRank || showFile {
            let scheme = systemScheme ?? environmentScheme
            let color = square.isLightSquare
                ? ChessTheme.darkSquare(for: scheme, boardTheme: boardTheme, highContrast: highContrast)
                : ChessTheme.lightSquare(for: scheme, boardTheme: boardTheme, highContrast: highContrast)
            ZStack {
                if showRank {
                    label(square.position.rankLabel, color: color)
                        .frame(width: size, height: size, alignment: .topLeading)
                }
                if showFile {
                    label(square.position.fileLetter, color: color)
                        .frame(width: size, height: size, alignment: .bottomTrailing)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func label(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: size * 0.25, weight: .semibold))
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, size * 0.045)
            .padding(.vertical, size * 0.015)
    }
}

#Preview("Chess Board") {
    ChessBoardView()
        .frame(width: 360)
        .padding()
        .background(TableAtmosphere())
}
