import SwiftUI

struct GameView: View {
    let configuration: PlayConfiguration

    @StateObject private var viewModel: GameViewModel
    @State private var isResignConfirmationPresented = false
    @State private var isNewGameConfirmationPresented = false
    @Environment(\.savedGames) private var savedGames
    private let restoringSavedGame: Bool
    @State private var isGameOverCardPresented = false
    @Environment(\.chessReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject private var preferences: AppPreferences
    @Environment(\.scenePhase) private var scenePhase
    @State private var isVisible = false
    @State private var isCoachPresented = false

    private func openCoach() {
        isGameOverCardPresented = false
        isCoachPresented = true
    }

    init(configuration: PlayConfiguration = .passAndPlay) {
        self.configuration = configuration
        self.restoringSavedGame = false
        _viewModel = StateObject(wrappedValue: GameViewModel(configuration: configuration))
    }

    init(saved: SavedGame) {
        if let configuration = saved.configuration, let game = saved.restoredGame() {
            let model = GameViewModel(game: game, configuration: configuration)
            model.restoreClock(saved.clock, gameID: saved.id)
            model.restoreSavedSettings(
                orientation: BoardOrientationPreference(rawValue: saved.orientation) ?? configuration.orientation,
                flipped: saved.boardFlipped
            )
            self.configuration = configuration
            self.restoringSavedGame = true
            _viewModel = StateObject(wrappedValue: model)
            _isGameOverCardPresented = State(initialValue: !game.isActive)
        } else {
            self.configuration = .passAndPlay
            self.restoringSavedGame = false
            _viewModel = StateObject(wrappedValue: GameViewModel())
        }
    }

    var body: some View {
        ZStack {
            TableAtmosphere()

            standardLayout
            if configuration.mode == .table {
                VStack {
                    tableChrome
                    Spacer()
                }
            }

            overlays
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
        .toolbar(configuration.hidesNavigationChrome ? .hidden : .automatic, for: .navigationBar)
        .statusBarHidden(configuration.mode == .table)
        .persistentSystemOverlays(configuration.mode == .table ? .hidden : .automatic)
        .toolbar {
            if !configuration.hidesNavigationChrome {
                ToolbarItem(placement: .principal) {
                    Text(viewModel.statusText)
                        .font(.subheadline.weight(.semibold))
                        .chessPrimaryText()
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
        .confirmationDialog(
            "Start a new game?",
            isPresented: $isNewGameConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Start New Game") {
                isGameOverCardPresented = false
                viewModel.startNewGame()
            }
            Button("Keep Playing", role: .cancel) {}
        } message: {
            Text("Your current game stays saved, and you can resume it from Home.")
        }
        .onChange(of: viewModel.isGameOver) { _, isOver in
            if isOver {
                isGameOverCardPresented = true
            }
        }
        .onChange(of: preferences.pieceTheme) { _, _ in
            viewModel.saveCurrentGame()
        }
        .onChange(of: preferences.boardTheme) { _, _ in
            viewModel.saveCurrentGame()
        }
        .sheet(isPresented: $isCoachPresented) {
            ChessCoachSheet(viewModel: viewModel)
                .presentationDetents(
                    ProcessInfo.processInfo.arguments.contains("-open-coach") ? [.large] : [.medium, .large]
                )
        }
        .onAppear {
            isVisible = true
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("-demo-saved"),
               let index = arguments.firstIndex(of: "-demo-review"),
               index + 1 < arguments.count, let ply = Int(arguments[index + 1]) {
                viewModel.review(at: ply < 0 ? viewModel.game.playedMoves.count : ply)
            }
            #endif
            if ProcessInfo.processInfo.arguments.contains("-open-coach") {
                isCoachPresented = true
            }
            if let savedGames {
                viewModel.attachPersistence(
                    store: savedGames,
                    preferences: preferences,
                    restoring: restoringSavedGame
                )
            }
            viewModel.beginIfNeeded()
            if scenePhase == .active {
                viewModel.activateClock()
            }
        }
        .onDisappear {
            isVisible = false
            viewModel.suspendClock()
            if viewModel.clock == nil { viewModel.saveCurrentGame() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && isVisible {
                viewModel.activateClock()
            } else {
                viewModel.suspendClock()
                if viewModel.clock == nil { viewModel.saveCurrentGame() }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            viewModel.suspendClock()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if isVisible {
                viewModel.activateClock()
            }
        }
    }

    private var chessBoard: some View {
        ChessBoardView(
            orientation: viewModel.boardOrientation,
            displaySquares: viewModel.displaySquares,
            pieces: viewModel.placedPieces,
            onSquareTap: handleTap,
            onDragSelect: viewModel.selectIfOwnPiece,
            onDrop: handleDrop,
            onIllegal: { ChessHaptics.illegal() },
            isReadOnly: viewModel.isReviewing
        )
    }

    private var standardLayout: some View {
        GeometryReader { geometry in
            let size = geometry.size
            if usesSideBySide(size) {
                sideBySideLayout(size: size)
            } else {
                StackedGameLayout(spacing: size.height < 600 ? 6 : 10) {
                    playerBar(for: topPlayerColor, isCompact: configuration.mode == .table)
                        .rotationEffect(.degrees(configuration.mode == .table ? 180 : 0))
                    chessBoard
                    playerBar(for: bottomPlayerColor, isCompact: configuration.mode == .table)
                    if configuration.mode != .table {
                        gameTools(showsFullPlayback: size.height >= size.width + 250)
                    }
                }
                .padding(.horizontal, size.width < 500 ? 10 : 16)
                .padding(.top, configuration.mode == .table ? 64 : 6)
                .padding(.bottom, 6)
            }
        }
    }

    private func usesSideBySide(_ size: CGSize) -> Bool {
        if size.width > size.height && size.width >= 480 {
            return true
        }
        // Moderately sized portrait windows fit a larger board above the
        // controls, while still keeping player names and clocks readable.
        if size.width < 800 {
            return false
        }
        return size.width >= 650 && (horizontalSizeClass == .regular || size.width >= size.height * 0.85)
    }

    private func sideBySideLayout(size: CGSize) -> some View {
        let compact = size.height < 500
        let padding: CGFloat = compact ? 8 : 20
        let gap: CGFloat = compact ? 12 : 24
        let topInset: CGFloat = configuration.mode == .table ? 58 : 0
        let availableWidth = max(0, size.width - padding * 2)
        let availableHeight = max(0, size.height - padding * 2 - topInset)
        let minimumPanel: CGFloat = size.width < 700 ? 200 : (size.height > size.width ? 260 : (size.width < 900 ? 250 : 300))
        let boardSide = max(0, min(availableHeight, availableWidth - gap - minimumPanel))
        let panelWidth = max(0, min(440, availableWidth - gap - boardSide))

        return HStack(spacing: gap) {
            chessBoard
                .frame(width: boardSide, height: boardSide)

            VStack(spacing: 8) {
            ScrollView {
                VStack(alignment: .leading, spacing: compact ? 8 : (size.height < 750 ? 10 : 14)) {
                    playerBar(for: topPlayerColor, isCompact: compact)
                        .rotationEffect(.degrees(configuration.mode == .table ? 180 : 0))
                    playerBar(for: bottomPlayerColor, isCompact: compact)

                    VStack(alignment: .leading, spacing: compact ? 5 : 10) {
                        HStack {
                            HomeSectionLabel(title: "Moves")
                            Spacer(minLength: 8)
                            if let control = viewModel.configuration.timeControl {
                                Label(panelWidth < 280 ? control.title : "Time control  \(control.title)", systemImage: "timer")
                                    .font(.footnote.weight(.semibold))
                                    .chessSupportingText()
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .accessibilityLabel("Time control \(control.title)")
                            }
                        }
                        if viewModel.game.playedMoves.isEmpty {
                            Text("No moves yet")
                                .font(.subheadline)
                                .chessSupportingText()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            MoveHistoryGrid(
                                moves: viewModel.game.playedMoves,
                                selectedPly: viewModel.reviewPly,
                                onSelect: { viewModel.review(at: $0) }
                            )
                        }
                    }
                    .padding(compact ? 8 : 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .chessGlassCard(cornerRadius: 18)

                    sidePanelCoach

                 }
                .frame(maxWidth: .infinity, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if configuration.mode != .table {
                VStack(spacing: 6) {
                    if viewModel.isReviewing {
                        MovePlaybackBanner(viewModel: viewModel, compact: compact || panelWidth < 280)
                    }
                    MovePlaybackControls(viewModel: viewModel, compact: compact || panelWidth < 280)
                }
            }
                    HStack(spacing: 8) {
                        Button(action: viewModel.undo) {
                            Group {
                                if compact {
                                    Text("Undo")
                                } else {
                                    Label("Undo", systemImage: "arrow.uturn.backward")
                                }
                            }
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity, minHeight: 40)
                        }
                        .disabled(!viewModel.canUndo)

                        if compact {
                            Button(action: openCoach) {
                                Image(systemName: "sparkles")
                                    .frame(minWidth: 24, minHeight: 40)
                            }
                            .accessibilityLabel("Coach")
                        }

                        if viewModel.clock != nil {
                            Button(action: viewModel.toggleClockPause) {
                                Group {
                                if compact {
                                    Text(viewModel.isClockPaused ? "Resume" : "Pause")
                                } else {
                                    Label(
                                        viewModel.isClockPaused ? "Resume" : "Pause",
                                        systemImage: viewModel.isClockPaused ? "play.fill" : "pause.fill"
                                    )
                                }
                            }
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(maxWidth: .infinity, minHeight: 40)
                            }
                            .disabled(viewModel.isGameOver)
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .buttonStyle(.glass)


            }
            .frame(width: panelWidth, height: size.height > size.width ? max(boardSide, min(availableHeight, 480)) : availableHeight)
        }
        .padding(.horizontal, padding)
        .padding(.top, padding + topInset)
        .padding(.bottom, padding)
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder
    private var sidePanelCoach: some View {
        ChessCoachPanel(viewModel: viewModel, autoStart: ProcessInfo.processInfo.arguments.contains("-open-coach-panel"), compact: true)
            .disabled(viewModel.isReviewing)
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

            Button(action: viewModel.undo) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.body.weight(.semibold))
                    .padding(10)
            }
            .buttonStyle(.glass)
            .disabled(!viewModel.canUndo)
            .accessibilityLabel("Undo")

            Button(action: openCoach) {
                Image(systemName: "sparkles")
                    .font(.body.weight(.semibold))
                    .padding(10)
            }
            .buttonStyle(.glass)
            .accessibilityLabel("Coach")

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

            Menu("Piece Set") {
                ForEach(PieceTheme.allCases) { theme in
                    Button {
                        preferences.pieceTheme = theme
                    } label: {
                        if preferences.pieceTheme == theme {
                            Label(theme.title, systemImage: "checkmark")
                        } else {
                            Text(theme.title)
                        }
                    }
                }
            }

            if viewModel.clock != nil {
                Button {
                    viewModel.toggleClockPause()
                } label: {
                    Label(
                        viewModel.isClockPaused ? "Resume Clock" : "Pause Clock",
                        systemImage: viewModel.isClockPaused ? "play.fill" : "pause.fill"
                    )
                }
                .disabled(viewModel.isGameOver)
            }

            if viewModel.isReviewing {
                Button("Back to live", action: viewModel.returnToLive)
            } else {
                Button {
                    viewModel.reviewStart()
                } label: {
                    Label("Review moves", systemImage: "clock.arrow.circlepath")
                }
                .disabled(!viewModel.canReview)
            }

            Button("Undo", action: viewModel.undo)
                .disabled(!viewModel.canUndo)

            Button("Resign") {
                isResignConfirmationPresented = true
            }
            .disabled(!viewModel.canResign)

            Button("Offer Draw", action: viewModel.offerDraw)
                .disabled(!viewModel.canOfferDraw)

            Button {
                openCoach()
            } label: {
                Label("Coach", systemImage: "sparkles")
            }
            .disabled(viewModel.isReviewing)

            Button("New Game") {
                viewModel.updateClock()
                if viewModel.game.isActive &&
                    (!viewModel.game.playedMoves.isEmpty || viewModel.hasSavedGame) {
                    isNewGameConfirmationPresented = true
                } else {
                    isGameOverCardPresented = false
                    viewModel.startNewGame()
                }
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

        if viewModel.isClockPaused && !viewModel.isGameOver {
            dimmingScrim
            VStack(spacing: 14) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(ChessTheme.accent)
                Text("Game paused")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .chessPrimaryText()
                Button("Resume") {
                    viewModel.toggleClockPause()
                }
                .buttonStyle(.glassProminent)
                .tint(Color(chessHex: 0x087F86))
                .controlSize(.large)
            }
            .padding(28)
            .background(Color(chessHex: 0x034953), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .chessGlassCard(cornerRadius: 28)
            .accessibilityAddTraits(.isModal)
        }

        if isGameOverCardPresented && !viewModel.isReviewing {
            dimmingScrim
            GameOverCard(
                status: viewModel.game.status,
                onNewGame: {
                    isGameOverCardPresented = false
                    viewModel.startNewGame()
                },
                onDismiss: { isGameOverCardPresented = false },
                onCoach: { openCoach() }
            )
        }
    }

    private func gameTools(showsFullPlayback: Bool) -> some View {
        VStack(spacing: showsFullPlayback ? 8 : 6) {
            // Both rows stay in the layout at all times (one is faded out), so
            // entering or leaving review never changes the tools' height and the
            // board does not shift.
            ZStack {
                liveTools(includesReviewButton: !showsFullPlayback)
                    .opacity(viewModel.isReviewing ? 0 : 1)
                    .allowsHitTesting(!viewModel.isReviewing)
                    .accessibilityHidden(viewModel.isReviewing)
                HStack(spacing: 8) {
                    MovePlaybackBanner(viewModel: viewModel, compact: !showsFullPlayback)
                    MoveRecordView(
                        moves: viewModel.game.playedMoves,
                        selectedPly: viewModel.reviewPly,
                        onSelect: { viewModel.review(at: $0) },
                        iconOnly: true
                    )
                    .frame(width: 48)
                }
                .frame(maxWidth: .infinity)
                .opacity(viewModel.isReviewing ? 1 : 0)
                .allowsHitTesting(viewModel.isReviewing)
                .accessibilityHidden(!viewModel.isReviewing)
            }
            MovePlaybackControls(viewModel: viewModel, compact: !showsFullPlayback)
                .opacity(showsFullPlayback || viewModel.isReviewing ? 1 : 0)
                .allowsHitTesting(showsFullPlayback || viewModel.isReviewing)
                .accessibilityHidden(!(showsFullPlayback || viewModel.isReviewing))
        }
        .frame(maxWidth: .infinity)
    }

    private func liveTools(includesReviewButton: Bool) -> some View {
        HStack(spacing: 8) {
            MoveRecordView(moves: viewModel.game.playedMoves, onSelect: { viewModel.review(at: $0) })

            if includesReviewButton {
                Button(action: viewModel.reviewBack) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.glass)
                .disabled(!viewModel.canReview)
                .accessibilityLabel("Review moves")
            }

            Button(action: openCoach) {
                Image(systemName: "sparkles")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.glass)
            .accessibilityLabel("Coach")

            Button(action: viewModel.undo) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.body.weight(.semibold))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.glass)
            .disabled(!viewModel.canUndo)
            .accessibilityLabel("Undo")
        }
    }

    private func playerBar(for color: ChessPieceColor, isCompact: Bool = false) -> some View {
        let thinking = viewModel.isComputerThinking
            && viewModel.configuration.participant(for: color) == .computer
        return PlayerBarView(
            name: viewModel.playerName(for: color),
            detail: viewModel.playerDetail(for: color),
            color: color,
            isToMove: viewModel.game.currentTurn == color && viewModel.game.isActive && !thinking,
            isThinking: thinking,
            captured: viewModel.capturedPieces(of: color.nextTurn),
            materialAdvantage: viewModel.materialScore(for: color),
            isCompact: isCompact,
            clockTime: viewModel.clock?.remaining(for: color),
            clockActive: viewModel.clock != nil && viewModel.game.isActive && viewModel.game.currentTurn == color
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

private struct StackedGameLayout: Layout {
    var spacing: CGFloat

    private func metrics(width: CGFloat, height: CGFloat?, subviews: Subviews) -> (board: CGFloat, heights: [CGFloat], total: CGFloat) {
        var heights = subviews.indices.map { index -> CGFloat in
            if index == 1 { return 0 }
            return subviews[index].sizeThatFits(.init(width: width, height: nil)).height
        }
        let controls = heights.reduce(0, +) + spacing * CGFloat(max(0, subviews.count - 1))
        var board = width
        if let height, height.isFinite {
            board = max(0, min(width, height - controls))
        }
        if subviews.count > 1 { heights[1] = board }
        return (board, heights, board + controls)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        let result = metrics(width: width, height: proposal.height, subviews: subviews)
        return CGSize(width: width, height: proposal.height ?? result.total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = metrics(width: bounds.width, height: bounds.height, subviews: subviews)
        var y = bounds.minY + max(0, (bounds.height - result.total) / 2)
        for index in subviews.indices {
            let width = index == 1 ? result.board : bounds.width
            subviews[index].place(
                at: CGPoint(x: bounds.midX, y: y),
                anchor: .top,
                proposal: ProposedViewSize(width: width, height: result.heights[index])
            )
            y += result.heights[index] + spacing
        }
    }
}

private struct MoveHistoryGrid: View {
    let moves: [PlayedMove]
    let selectedPly: Int?
    let onSelect: (Int) -> Void

    private struct Entry {
        var text = ""
        var ply = 0
    }
    private struct Row: Identifiable {
        let id: Int
        var white = Entry()
        var black = Entry()
    }

    private var rows: [Row] {
        var result: [Row] = []
        for (index, played) in moves.enumerated() {
            let entry = Entry(text: played.san, ply: index + 1)
            if played.color == .white || result.isEmpty {
                var row = Row(id: result.count)
                if played.color == .white {
                    row.white = entry
                } else {
                    row.white = Entry(text: "…")
                    row.black = entry
                }
                result.append(row)
            } else {
                result[result.count - 1].black = entry
            }
        }
        return result
    }

    var body: some View {
        LazyVGrid(columns: [
            GridItem(.fixed(28), alignment: .leading),
            GridItem(.flexible(), alignment: .leading),
            GridItem(.flexible(), alignment: .leading)
        ], spacing: 2) {
            ForEach(rows) { row in
                Text(String(row.id + 1) + ".")
                    .chessSupportingText()
                PlaybackMoveButton(text: row.white.text, ply: row.white.ply,
                                   selected: selectedPly == row.white.ply, onSelect: onSelect)
                    .id("playback-move-" + String(row.white.ply))
                PlaybackMoveButton(text: row.black.text, ply: row.black.ply,
                                   selected: selectedPly == row.black.ply, onSelect: onSelect)
                    .id("playback-move-" + String(row.black.ply))
            }
        }
        .font(.subheadline.monospaced())
    }
}
