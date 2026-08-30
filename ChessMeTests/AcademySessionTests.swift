import Foundation
import Testing
@testable import ChessMe

@MainActor
struct AcademySessionTests {
    @Test func validRookMoveAdvancesTheIdea() {
        let session = makeSession(LessonCatalog.rook)

        let result = session.attemptMove(
            from: TestPosition.square("d4"),
            to: TestPosition.square("d8")
        )

        #expect(result.isCorrect)
        #expect(session.didSucceed)
        #expect(session.state.board.piece(at: TestPosition.square("d8"))?.type == .rook)
        #expect(session.feedback == LessonCatalog.rook.steps[0].successMessage)
    }

    @Test func diagonalRookMoveIsTaughtNotRejectedSilently() {
        let session = makeSession(LessonCatalog.rook)

        let result = session.attemptMove(
            from: TestPosition.square("d4"),
            to: TestPosition.square("f6")
        )

        #expect(result.teachingMessage == "Rooks move straight — across or up and down. Try again.")
        #expect(!session.didSucceed)
        #expect(session.state.board.piece(at: TestPosition.square("d4"))?.type == .rook)
        #expect(session.stepIndex == 0)
    }

    @Test func blockedRookPathIsExplained() {
        let session = makeSession(LessonCatalog.rook)
        completeCurrent(session)

        #expect(session.currentStep.id == "rook-distance")
        completeCurrent(session)
        #expect(session.currentStep.id == "rook-block")

        let result = session.attemptMove(
            from: TestPosition.square("a4"),
            to: TestPosition.square("a8")
        )

        #expect(result.teachingMessage == "Pieces block the rook’s path.")
        #expect(session.state.board.piece(at: TestPosition.square("a4"))?.type == .rook)
    }

    @Test func hintProgressionGuidesThenHighlights() {
        let session = makeSession(LessonCatalog.rook)

        #expect(session.highlightedSquares.isEmpty)
        #expect(session.canRevealHint)

        session.revealHint()
        #expect(session.currentHintText == LessonCatalog.rook.steps[0].hints[0].text)
        #expect(session.highlightedSquares.contains(TestPosition.square("d4")))

        session.revealHint()
        #expect(session.currentHintText == LessonCatalog.rook.steps[0].hints[1].text)
        #expect(session.highlightedSquares.contains(TestPosition.square("d5")))
        #expect(!session.canRevealHint)
    }

    @Test func completingEveryStepMarksTheLessonComplete() {
        let defaults = UserDefaults(suiteName: "academy.session.\(UUID().uuidString)")!
        let progress = AcademyProgressStore(defaults: defaults)
        let session = AcademySession(lesson: LessonCatalog.knight, progress: progress)

        while !session.isLessonComplete {
            let step = session.currentStep
            let destination = firstGoal(of: step, in: session.state)
            let result = session.attemptMove(from: step.movablePiece, to: destination)
            #expect(result.isCorrect)
            session.advance()
        }

        #expect(progress.isCompleted(LessonCatalog.knightID))
        #expect(progress.currentStepID(for: LessonCatalog.knightID) == nil)
    }

    @Test func bishopStraightMoveIsTaught() {
        let session = makeSession(LessonCatalog.bishop)
        let result = session.attemptMove(
            from: TestPosition.square("e4"),
            to: TestPosition.square("e7")
        )
        #expect(result.teachingMessage == "Bishops don’t go straight. They travel on the diagonal.")
    }

    @Test func knightSlidingMoveIsTaught() {
        let session = makeSession(LessonCatalog.knight)
        let result = session.attemptMove(
            from: TestPosition.square("e4"),
            to: TestPosition.square("e6")
        )
        #expect(result.teachingMessage == "Knights don’t slide. They jump in an L: two squares, then one to the side.")
    }

    private func makeSession(_ lesson: ChessLesson) -> AcademySession {
        let defaults = UserDefaults(suiteName: "academy.session.\(UUID().uuidString)")!
        return AcademySession(lesson: lesson, progress: AcademyProgressStore(defaults: defaults))
    }

    private func completeCurrent(_ session: AcademySession) {
        let destination = firstGoal(of: session.currentStep, in: session.state)
        _ = session.attemptMove(from: session.currentStep.movablePiece, to: destination)
        session.advance()
    }

    private func firstGoal(of step: LessonStep, in state: GameState) -> ChessPosition {
        let engine = ChessEngine()
        let squares = step.objective.goalSquares(in: state, from: step.movablePiece, engine: engine)
        if let first = squares.first {
            return first
        }
        Issue.record("Lesson step \(step.id) has no goal squares")
        return step.movablePiece
    }
}

private extension LessonAttempt {
    var isCorrect: Bool {
        if case .correct = self { return true }
        return false
    }

    var teachingMessage: String? {
        if case .teaching(let message) = self { return message }
        return nil
    }
}
