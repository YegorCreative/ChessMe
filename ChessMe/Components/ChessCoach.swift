import Foundation
import Combine
import SwiftUI

#if canImport(FoundationModels)
import FoundationModels
#endif

nonisolated enum ChessCoachRequest: String, CaseIterable, Identifiable, Sendable {
    case explainLastMove
    case hint
    case summary

    var id: String { rawValue }

    var title: String {
        switch self {
        case .explainLastMove: return "Explain last move"
        case .hint: return "Give me a hint"
        case .summary: return "Summarize game"
        }
    }

    var systemImage: String {
        switch self {
        case .explainLastMove: return "text.bubble"
        case .hint: return "lightbulb"
        case .summary: return "flag.checkered"
        }
    }
}

nonisolated struct ChessCoachFacts: Sendable {
    var prompt: String
    var factLines: [String]
    var engineMove: String?

    static func make(for game: ChessGame, request: ChessCoachRequest) -> ChessCoachFacts {
        let engine = ChessEngine()
        let search = ChessSearch()
        let profile = ChessSearch.Profile(maxDepth: 3, timeLimit: .milliseconds(350), tolerance: 0)

        var lines: [String] = []
        var facts: [String] = []
        var engineMove: String?

        let beforeHistory = ChessGame(state: game.initialState, engine: engine)
        var replay = beforeHistory
        var checks = 0
        var captures = 0
        for played in game.playedMoves {
            replay.play(played.move, using: engine)
            if played.move.isCapture { captures += 1 }
            if replay.status == .check {
                checks += 1
            } else if case .checkmate = replay.status {
                checks += 1
            }
        }

        if let last = game.playedMoves.last {
            var before = game
            before.takeBack(plies: 1, using: engine)
            let piece = before.state.board.piece(at: last.move.from)
            var captured = before.state.board.piece(at: last.move.to)
            if last.move.isEnPassant {
                captured = ChessPiece(type: .pawn, color: last.color.nextTurn)
            }
            let bestBefore = search.bestMove(in: before.state, using: engine, profile: profile)
            let bestBeforeSAN = bestBefore.map { engine.san(for: $0, in: before.state) }
            let evalBefore = evaluation(of: before, search: search)
            let evalAfter = evaluation(of: game, search: search)

            let mover = last.color.displayName
            let pieceName = piece?.type.rawValue ?? "piece"
            var description = "\(mover) moved the \(pieceName) from \(last.move.from.algebraic) to \(last.move.to.algebraic) (\(last.san))."
            if last.move.isCastling {
                description = "\(mover) castled (\(last.san)), moving the king and rook together."
            }
            if let captured {
                description += " This captured \(captured.color.displayName)'s \(captured.type.rawValue)."
            }
            if let promotion = last.move.promotion {
                description += " The pawn became a \(promotion.rawValue)."
            }
            facts.append(description)
            if request == .explainLastMove, let piece, !last.move.isCastling {
                let lesson: String
                switch piece.type {
                case .pawn: lesson = "Pawns move forward and capture diagonally."
                case .knight: lesson = "Knights move in an L shape and can jump over other pieces."
                case .bishop: lesson = "Bishops move diagonally."
                case .rook: lesson = "Rooks move in straight lines along rows and columns."
                case .queen: lesson = "Queens can move in straight lines or diagonally."
                case .king: lesson = "The king moves one square in any direction and must stay safe."
                }
                facts.append("Chess lesson: \(lesson)")
            }
            facts.append("Engine evaluation before the move: \(describe(evalBefore)).")
            facts.append("Engine evaluation after the move: \(describe(evalAfter)).")
            if let bestBeforeSAN {
                facts.append("Engine's best move in the position before this move: \(bestBeforeSAN).")
                facts.append(bestBefore == last.move ? "The player chose the engine's best move." : "The engine preferred \(bestBeforeSAN) before this move.")
            }
            lines.append(description)
        } else {
            facts.append("No moves have been played yet.")
            lines.append("The game hasn't started yet.")
        }

        let currentEvaluation = evaluation(of: game, search: search)
        let white = material(.white, in: game.state)
        let black = material(.black, in: game.state)
        let materialText = white == black
            ? "White and Black have equal material (\(white) points each)."
            : "\(white > black ? "White" : "Black") has more material. White: \(white) points. Black: \(black) points."
        facts.append(materialText)
        facts.append("Current status: \(game.status.displayText(sideToMove: game.currentTurn))")
        facts.append("Captures so far: \(captures). Checks and checkmates so far: \(checks).")

        if game.isActive {
            if request == .hint {
                if let best = search.bestMove(in: game.state, using: engine, profile: profile) {
                    let san = engine.san(for: best, in: game.state)
                    let piece = game.state.board.piece(at: best.from)?.type.rawValue ?? "piece"
                    let next = engine.apply(best, to: game.state)
                    var hint = "\(game.currentTurn.displayName) can move the \(piece) from \(best.from.algebraic) to \(best.to.algebraic) (\(san))."
                    if best.isCapture {
                        hint += " This move captures a piece."
                    }
                    if engine.isInCheck(next.sideToMove, in: next) {
                        hint += " It gives check."
                    }
                    facts.append("Engine's best move now: \(hint)")
                    if request == .hint {
                        engineMove = san
                        lines = [hint]
                    }
                }
            }
        }
        if request != .hint {
            lines.append(materialText)
        }

        if request == .summary {
            facts.append("Total turns played (counting both players): \(game.playedMoves.count).")
            let notation = game.playedMoves.map { "\($0.color.displayName) \($0.san)" }
            if notation.count > 20 {
                facts.append("Opening moves: \(notation.prefix(8).joined(separator: ", ")).")
                facts.append("Final moves: \(notation.suffix(12).joined(separator: ", ")).")
            } else if !notation.isEmpty {
                facts.append("Moves: \(notation.joined(separator: ", ")).")
            }
            lines.insert(game.status.displayText(sideToMove: game.currentTurn), at: 0)
        } else if request == .hint {
            facts.append("Engine evaluation now: \(describe(currentEvaluation)).")
        }

        let task: String
        switch request {
        case .explainLastMove:
            task = "Teach a beginner about the last move. Write exactly two sentences. In the first sentence, say who moved which piece, from where, and to where, and mention a capture if one happened. In the second sentence, repeat the chess lesson provided below. Stop after those two sentences. If there was no last move, suggest moving a pawn or developing a knight."
        case .hint:
            task = "Give a friendly hint using only the engine's best move now. Explain it in simple words. Do not suggest any different move."
        case .summary:
            task = "Summarize this finished game, state the correct result kindly, and share one thing to remember for the next game."
        }

        return ChessCoachFacts(
            prompt: task + "\n\nFacts supplied by the chess engine:\n" + facts.map { "- " + $0 }.joined(separator: "\n"),
            factLines: lines,
            engineMove: engineMove
        )
    }

    private static func evaluation(of game: ChessGame, search: ChessSearch) -> Int {
        if let winner = game.status.winner {
            return winner == .white ? 100_000 : -100_000
        }
        if !game.isActive { return 0 }
        return search.whiteCentipawns(in: game.state)
    }

    private static func describe(_ score: Int) -> String {
        if score >= 100_000 { return "White has won" }
        if score <= -100_000 { return "Black has won" }
         let side: String
        if abs(score) < 50 {
            side = "roughly equal"
        } else if score >= 300 {
            side = "White is well ahead"
        } else if score > 0 {
            side = "White is slightly ahead"
        } else if score <= -300 {
            side = "Black is well ahead"
        } else {
            side = "Black is slightly ahead"
        }
        return side
    }

    private static func material(_ color: ChessPieceColor, in state: GameState) -> Int {
        var total = 0
        state.board.forEachPiece { _, piece in
            guard piece.color == color else { return }
            switch piece.type {
            case .pawn: total += 1
            case .knight, .bishop: total += 3
            case .rook: total += 5
            case .queen: total += 9
            case .king: break
            }
        }
        return total
    }
}

@MainActor
final class ChessCoachModel: ObservableObject {
    @Published private(set) var response = ""
    @Published private(set) var facts: ChessCoachFacts?
    @Published private(set) var isLoading = false
    @Published private(set) var usedFallback = false
    @Published private(set) var unavailableMessage: String?
    @Published private(set) var activeRequest: ChessCoachRequest?

    private var task: Task<Void, Never>?
    private var generation = UUID()

    init() {
        refreshAvailability()
    }

    func refreshAvailability() {
        #if canImport(FoundationModels)
        switch SystemLanguageModel.default.availability {
        case .available:
            unavailableMessage = nil
        case .unavailable(let reason):
            switch reason {
            case .deviceNotEligible:
                unavailableMessage = "Coach needs Apple Intelligence, which isn't available on this device. You can still play and learn as usual."
            case .appleIntelligenceNotEnabled:
                unavailableMessage = "Coach needs Apple Intelligence. Turn it on in Settings to get explanations and hints."
            case .modelNotReady:
                unavailableMessage = "Coach needs Apple Intelligence. It's getting ready now, so please try again a little later."
            @unknown default:
                unavailableMessage = "Coach needs Apple Intelligence, which isn't available right now."
            }
        }
        #else
        unavailableMessage = "Coach needs Apple Intelligence, which isn't available in this version of the app."
        #endif
    }

    func ask(_ request: ChessCoachRequest, game: ChessGame, allowHint: Bool) {
        refreshAvailability()
        guard unavailableMessage == nil else { return }
        if request == .hint && (!game.isActive || !allowHint) { return }
        if request == .summary && game.isActive { return }

        cancel()
        let id = UUID()
        generation = id
        activeRequest = request
        response = ""
        facts = nil
        usedFallback = false
        isLoading = true

        task = Task { [weak self] in
            let analysis = Task.detached(priority: .userInitiated) {
                ChessCoachFacts.make(for: game, request: request)
            }
            let facts = await withTaskCancellationHandler {
                await analysis.value
            } onCancel: {
                analysis.cancel()
            }
            guard !Task.isCancelled, let self, self.generation == id else { return }
            self.facts = facts

            #if canImport(FoundationModels)
            do {
                self.refreshAvailability()
                guard self.unavailableMessage == nil else {
                    self.isLoading = false
                    return
                }
                let session = LanguageModelSession(
                    model: SystemLanguageModel.default,
                    instructions: """
                    You are a kind, encouraging chess coach for children. Use short, simple English sentences.
                    Speak directly to the child. Do not mention "the engine", numeric scores, or lists of facts.
                    Explain only the facts provided by the chess engine. Do not calculate,
                    invent captures or checks, or choose or suggest any move other than one
                    supplied by the engine. Never claim to play a move. Write 2 to 4 sentences
                    without headings or bullet points. Include the useful chess details.
                    Do not add filler, vague advice, or statements that are not in the facts.
                    """
                )
                let result = try await session.respond(
                    to: facts.prompt,
                    options: GenerationOptions(samplingMode: .greedy, maximumResponseTokens: 180)
                )
                guard !Task.isCancelled, self.generation == id else { return }
                let text = result.content.trimmingCharacters(in: .whitespacesAndNewlines)
                if text.isEmpty {
                    self.response = facts.factLines.joined(separator: " ")
                    self.usedFallback = true
                } else {
                    self.response = text
                }
            } catch {
                guard !Task.isCancelled, self.generation == id else { return }
                self.refreshAvailability()
                self.response = facts.factLines.joined(separator: " ")
                self.usedFallback = true
            }
            #else
            self.response = facts.factLines.joined(separator: " ")
            self.usedFallback = true
            #endif
            self.isLoading = false
        }
    }

    func cancel() {
        generation = UUID()
        task?.cancel()
        task = nil
        isLoading = false
    }

    func clear() {
        cancel()
        response = ""
        facts = nil
        activeRequest = nil
        usedFallback = false
    }
}

struct ChessCoachPanel: View {
    @ObservedObject var viewModel: GameViewModel
    @StateObject private var coach = ChessCoachModel()
    var autoStart: Bool = false
    var compact: Bool = false

    @Environment(\.scenePhase) private var scenePhase

    private var hintAllowed: Bool {
        viewModel.game.isActive && viewModel.isHumanTurn && !viewModel.isComputerThinking
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 10 : 14) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Chess Coach")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                    Text("Explains moves right on your device")
                        .font(.caption)
                        .chessSupportingText()
                }
            } icon: {
                Image(systemName: "sparkles")
                    .foregroundStyle(ChessTheme.accent)
                    .font(.title2)
            }
            .chessPrimaryText()

            if let message = coach.unavailableMessage {
                Text(message)
                    .font(.subheadline)
                    .chessSupportingText()
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                if compact {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { actions }
                        VStack(spacing: 8) { actions }
                    }
                } else {
                    VStack(spacing: 8) { actions }
                }

                if coach.isLoading {
                    HStack(spacing: 10) {
                        ProgressView().tint(.white)
                        Text("Coach is looking at the game…")
                            .font(.subheadline)
                            .chessSupportingText()
                    }
                } else if !coach.response.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        if let move = coach.facts?.engineMove {
                            Text("Engine hint: \(move)")
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundStyle(ChessTheme.accent)
                        }
                        if coach.usedFallback {
                            Text("Coach couldn't write an explanation this time. Here's what the chess engine found.")
                                .font(.caption)
                                .chessSupportingText()
                        }
                        Text(coach.response)
                            .font(.body)
                            .chessPrimaryText()
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityElement(children: .combine)
                } else if viewModel.game.playedMoves.isEmpty && !viewModel.isGameOver {
                    Text("Make a move, or ask for a hint to get started.")
                        .font(.subheadline)
                        .chessSupportingText()
                }
            }
        }
        .padding(compact ? 12 : 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chessGlassCard(cornerRadius: 22)
        .onAppear {
            coach.refreshAvailability()
            if autoStart {
                let request: ChessCoachRequest
                if viewModel.isGameOver {
                    request = .summary
                } else if !viewModel.game.playedMoves.isEmpty {
                    request = .explainLastMove
                } else {
                    request = .hint
                }
                coach.ask(request, game: viewModel.game, allowHint: hintAllowed)
            }
        }
        .onChange(of: viewModel.game) { _, _ in
            coach.clear()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { coach.refreshAvailability() }
        }
        .onDisappear {
            coach.cancel()
        }
    }

    @ViewBuilder
    private var actions: some View {
        if viewModel.isGameOver {
            action(.summary)
        }
        action(.explainLastMove)
            .disabled(viewModel.game.playedMoves.isEmpty)
        if !viewModel.isGameOver {
            action(.hint)
                .disabled(!hintAllowed)
        }
    }

    private func action(_ request: ChessCoachRequest) -> some View {
        Button {
            coach.ask(request, game: viewModel.game, allowHint: hintAllowed)
        } label: {
            HStack {
                Label(request.title, systemImage: request.systemImage)
                    .lineLimit(compact ? 1 : nil)
                if !compact { Spacer() }
                if coach.activeRequest == request {
                    Image(systemName: "checkmark")
                        .accessibilityHidden(true)
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, compact ? 8 : 12)
            .frame(maxWidth: compact ? .infinity : nil, minHeight: 42)
            .background(
                Color.white.opacity(coach.activeRequest == request ? 0.20 : 0.09),
                in: RoundedRectangle(cornerRadius: 13, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ChessPressButtonStyle())
    }
}

struct ChessCoachSheet: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                TableAtmosphere()
                ScrollView {
                    ChessCoachPanel(viewModel: viewModel, autoStart: true)
                        .padding(16)
                        .frame(maxWidth: 640)
                        .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Coach")
            .navigationBarTitleDisplayMode(.inline)
            .chessNavigationStyle()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .environment(\.colorScheme, .dark)
    }
}
