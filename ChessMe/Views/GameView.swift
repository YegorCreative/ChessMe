import SwiftUI

struct GameView: View {
    let configuration: PlayConfiguration

    @StateObject private var viewModel: GameViewModel
    @State private var isResignConfirmationPresented = false
    @State private var isGameOverCardPresented = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    init(configuration: PlayConfiguration = .passAndPlay) {
        self.configuration = configuration
        _viewModel = StateObject(wrappedValue: GameViewModel(configuration: configuration))
    }

    var body: some View {
        ZStack {
            TableAtmosphere()

            if configuration.mode == .table {
                tableLayout
                VStack {
                    tableChrome
                    Spacer()
                }
            } else {
                standardLayout
            }

            overlays
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(configuration.hidesNavigationChrome ? .hidden : .automatic, for: .navigationBar)
        .statusBarHidden(configuration.mode == .table)
        .persistentSystemOverlays(configuration.mode == .table ? .hidden : .automatic)
        .toolbar {
            if !configuration.hidesNavigationChrome {
                ToolbarItem(placement: .principal) {
                    Text(viewModel.statusText)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                if configuration.showsManualFlip {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            viewModel.flipBoard()
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                        .accessibilityLabel("Flip board")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    gameMenu
                }
            }
        }
        .confirmationDialog(
            "Resign this game?",
            isPresented: $isResignConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Resign", role: .destructive) {
                viewModel.resign()
                presentGameOverIfNeeded()
            }
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: viewModel.isGameOver) { _, isOver in
            if isOver {
                isGameOverCardPresented = true
            }
        }
        .onAppear {
            viewModel.beginIfNeeded()
        }
    }

    private var standardLayout: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 4)

            VStack(spacing: 8) {
                playerBar(for: topPlayerColor)

                ChessBoardView(
                    orientation: viewModel.boardOrientation,
                    displaySquares: viewModel.displaySquares,
                    pieces: viewModel.placedPieces,
                    onSquareTap: handleTap,
                    onDragSelect: viewModel.selectIfOwnPiece,
                    onDrop: handleDrop,
                    onIllegal: { ChessHaptics.illegal() }
                )
                .layoutPriority(1)

                playerBar(for: bottomPlayerColor)
            }

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }

    private var tableLayout: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
            let chrome: CGFloat = isLandscape ? 38 : 42
            let gutter: CGFloat = isLandscape ? 8 : 10
            let boardSide = min(
                geometry.size.width - gutter * 2,
                geometry.size.height - chrome * 2 - gutter * 2
            )

            VStack(spacing: gutter) {
                playerBar(for: .black)
                    .rotationEffect(.degrees(180))

                ChessBoardView(
                    orientation: .whiteAtBottom,
                    displaySquares: viewModel.displaySquares,
                    pieces: viewModel.placedPieces,
                    onSquareTap: handleTap,
                    onDragSelect: viewModel.selectIfOwnPiece,
                    onDrop: handleDrop,
                    onIllegal: { ChessHaptics.illegal() }
                )
                .frame(width: boardSide, height: boardSide)

                playerBar(for: .white)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, gutter)
        }
    }

    private var tableChrome: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.body.weight(.semibold))
                    .padding(10)
            }
            .buttonStyle(.glass)
            .accessibilityLabel("Back")

            Spacer()

            gameMenu
                .buttonStyle(.glass)
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 2)
    }

    private var gameMenu: some View {
        Menu {
            if configuration.showsOrientationMenu {
                Section("Board") {
                    ForEach(BoardOrientationPreference.allCases) { option in
                        Button {
                            viewModel.setOrientation(option)
                        } label: {
                            if viewModel.orientationPreference == option {
                                Label(option.title, systemImage: "checkmark")
                            } else {
                                Text(option.title)
                            }
                        }
                    }
                }
            }

            Button("Resign") {
                isResignConfirmationPresented = true
            }
            .disabled(!viewModel.canResignOrOfferDraw)

            Button("Offer Draw", action: viewModel.offerDraw)
                .disabled(!viewModel.canResignOrOfferDraw)

            Button("New Game") {
                isGameOverCardPresented = false
                viewModel.startNewGame()
            }
        } label: {
            Image(systemName: "ellipsis")
                .padding(10)
        }
        .accessibilityLabel("Game actions")
    }

    @ViewBuilder
    private var overlays: some View {
        if viewModel.pendingPromotion != nil {
            dimmingScrim
            PromotionPickerView(color: viewModel.game.currentTurn) { type in
                let previousMoveCount = viewModel.game.playedMoves.count
                viewModel.choosePromotion(type)
                playMoveFeedback(previousMoveCount: previousMoveCount)
            }
        }

        if let offer = viewModel.drawOfferFrom {
            dimmingScrim
            DrawOfferCard(
                from: offer,
                onAccept: {
                    viewModel.acceptDraw()
                    presentGameOverIfNeeded()
                },
                onDecline: viewModel.declineDraw
            )
        }

        if isGameOverCardPresented {
            dimmingScrim
            GameOverCard(
                status: viewModel.game.status,
                onNewGame: {
                    isGameOverCardPresented = false
                    viewModel.startNewGame()
                },
                onDismiss: { isGameOverCardPresented = false }
            )
        }
    }

    private func playerBar(for color: ChessPieceColor) -> some View {
        PlayerBarView(
            name: viewModel.playerName(for: color),
            color: color,
            isToMove: viewModel.game.currentTurn == color && viewModel.game.isActive,
            captured: viewModel.capturedPieces(of: color.nextTurn),
            materialAdvantage: viewModel.materialScore(for: color)
        )
    }

    private var dimmingScrim: some View {
        Color.black.opacity(0.18)
            .ignoresSafeArea()
            .allowsHitTesting(true)
    }

    private var topPlayerColor: ChessPieceColor {
        viewModel.boardOrientation == .blackAtBottom ? .white : .black
    }

    private var bottomPlayerColor: ChessPieceColor {
        viewModel.boardOrientation == .blackAtBottom ? .black : .white
    }

    private func handleTap(_ position: ChessPosition) {
        let previousMoveCount = viewModel.game.playedMoves.count
        let result = viewModel.handleTap(at: position)
        react(to: result, previousMoveCount: previousMoveCount)
    }

    private func handleDrop(_ from: ChessPosition, _ to: ChessPosition) -> BoardInteractionResult {
        let previousMoveCount = viewModel.game.playedMoves.count
        let result = viewModel.attemptMove(from: from, to: to)
        react(to: result, previousMoveCount: previousMoveCount)
        return result
    }

    private func react(to result: BoardInteractionResult, previousMoveCount: Int) {
        switch result {
        case .selected, .switched:
            ChessHaptics.select()
        case .illegal:
            ChessHaptics.illegal()
        case .moved:
            playMoveFeedback(previousMoveCount: previousMoveCount)
        case .promotionPending:
            ChessHaptics.select()
        case .deselected, .ignored:
            break
        }
    }

    private func playMoveFeedback(previousMoveCount: Int) {
        let move = viewModel.game.playedMoves.last?.move
        if move?.isCapture == true {
            ChessHaptics.capture()
        } else {
            ChessHaptics.move()
        }

        if viewModel.isGameOver {
            ChessHaptics.gameOver()
            isGameOverCardPresented = true
        } else if viewModel.game.status == .check {
            ChessHaptics.check()
        }

        _ = previousMoveCount
        _ = reduceMotion
        _ = horizontalSizeClass
    }

    private func presentGameOverIfNeeded() {
        if viewModel.isGameOver {
            isGameOverCardPresented = true
        }
    }
}

#Preview("Pass & Play") {
    NavigationStack {
        GameView(configuration: .passAndPlay)
    }
}

#Preview("Table") {
    NavigationStack {
        GameView(configuration: .table)
    }
}
