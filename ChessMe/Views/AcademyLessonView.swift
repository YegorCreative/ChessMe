import SwiftUI

struct AcademyLessonView: View {
    let lesson: ChessLesson
    @EnvironmentObject private var progress: AcademyProgressStore

    var body: some View {
        AcademyLessonBoard(lesson: lesson, progress: progress)
    }
}

private struct AcademyLessonBoard: View {
    let lesson: ChessLesson

    @StateObject private var session: AcademySession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dismiss) private var dismiss
    @State private var successPulse = false

    init(lesson: ChessLesson, progress: AcademyProgressStore) {
        self.lesson = lesson
        _session = StateObject(wrappedValue: AcademySession(lesson: lesson, progress: progress))
    }

    var body: some View {
        ZStack {
            TableAtmosphere()

            Group {
                if usesSideBySideLayout {
                    landscapeLayout
                } else {
                    portraitLayout
                }
            }
            .padding(.horizontal, usesSideBySideLayout ? 20 : 16)
            .padding(.vertical, 8)

            if session.isLessonComplete {
                dimmingScrim
                completionCard
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .onChange(of: session.didSucceed) { _, succeeded in
            guard succeeded else { return }
            ChessHaptics.lessonSuccess()
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 0.28)) {
                successPulse = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    successPulse = false
                }
            }
        }
    }

    private var usesSideBySideLayout: Bool {
        horizontalSizeClass == .regular && verticalSizeClass == .compact
    }

    private var portraitLayout: some View {
        VStack(spacing: 10) {
            teachingPanel

            ChessBoardView(
                orientation: .whiteAtBottom,
                displaySquares: session.displaySquares,
                pieces: session.placedPieces,
                onSquareTap: handleTap,
                onDragSelect: session.selectIfTeachingPiece,
                onDrop: handleDrop,
                onIllegal: {}
            )
            .layoutPriority(1)
            .scaleEffect(successPulse ? 1.012 : 1)

            stepFooter
        }
    }

    private var landscapeLayout: some View {
        GeometryReader { geometry in
            let panelWidth = min(360, max(280, geometry.size.width * 0.30))
            HStack(alignment: .center, spacing: 24) {
                VStack(alignment: .leading, spacing: 14) {
                    Spacer(minLength: 0)
                    teachingPanel
                    stepFooter
                    Spacer(minLength: 0)
                }
                .frame(width: panelWidth)

                ChessBoardView(
                    orientation: .whiteAtBottom,
                    displaySquares: session.displaySquares,
                    pieces: session.placedPieces,
                    onSquareTap: handleTap,
                    onDragSelect: session.selectIfTeachingPiece,
                    onDrop: handleDrop,
                    onIllegal: {}
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    private var teachingPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(session.currentStep.prompt)
                .font(.body.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            Text(session.currentStep.coaching)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let feedback = session.feedback {
                Text(feedback)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(session.didSucceed ? ChessTheme.accent : .primary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if let hint = session.currentHintText {
                Text(hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .chessGlassCard(cornerRadius: 20)
        .accessibilityElement(children: .combine)
    }

    private var stepFooter: some View {
        HStack(spacing: 10) {
            Text("\(session.stepIndex + 1) of \(session.stepCount)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityLabel("Step \(session.stepIndex + 1) of \(session.stepCount)")

            Spacer()

            if session.didSucceed {
                Button(session.isLastStep ? "Finish" : "Continue") {
                    successPulse = false
                    session.advance()
                }
                .buttonStyle(.glass)
                .controlSize(.small)
            } else {
                Button("Hint") {
                    session.revealHint()
                    ChessHaptics.lessonHint()
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .disabled(!session.canRevealHint)
            }
        }
        .padding(.horizontal, 4)
    }

    private var completionCard: some View {
        VStack(spacing: 14) {
            Text("You understand the \(lesson.title.lowercased()).")
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)

            Text("That’s the whole idea. Next, whenever you’re ready.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Back to the path") {
                dismiss()
            }
            .buttonStyle(.glass)
            .controlSize(.large)

            Button("Replay") {
                session.replay()
            }
            .buttonStyle(.glass)
        }
        .padding(24)
        .frame(maxWidth: 320)
        .chessGlassCard(cornerRadius: 28)
        .accessibilityAddTraits(.isModal)
    }

    private var dimmingScrim: some View {
        Color.black.opacity(0.16)
            .ignoresSafeArea()
            .allowsHitTesting(true)
    }

    private func handleTap(_ position: ChessPosition) {
        react(to: session.handleTap(at: position))
    }

    private func handleDrop(_ from: ChessPosition, _ to: ChessPosition) -> BoardInteractionResult {
        let result = session.attemptMove(from: from, to: to)
        react(to: result)
        switch result {
        case .correct:
            return .moved
        case .teaching:
            return .illegal
        case .ignored:
            return .ignored
        }
    }

    private func react(to result: LessonAttempt) {
        switch result {
        case .correct:
            break
        case .teaching:
            ChessHaptics.illegal()
        case .ignored:
            if session.selectedPosition != nil {
                ChessHaptics.select()
            }
        }
    }
}
