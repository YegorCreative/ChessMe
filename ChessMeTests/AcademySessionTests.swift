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

    @Test func everyAuthoredLessonCanBeFinished() {
        for lesson in LessonCatalog.learnThePieces.authoredLessons {
            let session = makeSession(lesson)
            var stepsTaken = 0
            while !session.isLessonComplete {
                stepsTaken += 1
                #expect(stepsTaken <= lesson.steps.count)
                let step = session.currentStep
                let destination = firstGoal(of: step, in: session.state)
                let result = session.attemptMove(from: step.movablePiece, to: destination)
                #expect(result.isCorrect)
                session.advance()
            }
            #expect(session.isLessonComplete)
        }

        #expect(LessonCatalog.learnThePieces.authoredLessons.count == 12)
    }

    @Test func openingLessonsCanBeFinished() {
        for lesson in LessonCatalog.howToStart.authoredLessons {
            let session = makeSession(lesson)
            var stepsTaken = 0
            while !session.isLessonComplete {
                stepsTaken += 1
                #expect(stepsTaken <= lesson.steps.count)
                let step = session.currentStep
                let destination = firstGoal(of: step, in: session.state)
                let result = session.attemptMove(from: step.movablePiece, to: destination)
                #expect(result.isCorrect)
                session.advance()
            }
            #expect(session.isLessonComplete)
        }

        #expect(LessonCatalog.howToStart.authoredLessons.count == 6)
    }

    @Test func aShortPawnPushDoesNotClaimTheCenter() {
        let session = makeSession(LessonCatalog.openingCenter)
        let result = session.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e3"))
        #expect(result.teachingMessage == "One square is quiet. Two squares claims the center.")
        #expect(!session.didSucceed)
    }

    @Test func theEarlyKnightBelongsOnF3() {
        let session = makeSession(LessonCatalog.openingKnights)
        let result = session.attemptMove(from: TestPosition.square("g1"), to: TestPosition.square("h3"))
        #expect(result.teachingMessage == "Toward the center. f3 watches e5. The rim does not.")
    }

    @Test func promotionBecomesAQueen() {
        let session = makeSession(LessonCatalog.promotion)
        let destination = firstGoal(of: session.currentStep, in: session.state)
        _ = session.attemptMove(from: session.currentStep.movablePiece, to: destination)
        #expect(session.state.board.piece(at: destination)?.type == .queen)
    }

    @Test func castlingBringsTheRookAcross() {
        let session = makeSession(LessonCatalog.castling)
        _ = session.attemptMove(from: TestPosition.square("e1"), to: TestPosition.square("g1"))
        #expect(session.didSucceed)
        #expect(session.state.board.piece(at: TestPosition.square("g1"))?.type == .king)
        #expect(session.state.board.piece(at: TestPosition.square("f1"))?.type == .rook)
    }

    @Test func enPassantRemovesThePawnThatPassed() {
        let session = makeSession(LessonCatalog.enPassant)
        _ = session.attemptMove(from: TestPosition.square("e5"), to: TestPosition.square("d6"))
        #expect(session.didSucceed)
        #expect(session.state.board.piece(at: TestPosition.square("d6"))?.type == .pawn)
        #expect(session.state.board.piece(at: TestPosition.square("d5")) == nil)
    }

    @Test func stalemateIsTaughtInsteadOfAccepted() {
        let session = makeSession(LessonCatalog.checkmate)
        completeCurrent(session)
        completeCurrent(session)
        #expect(session.currentStep.id == "mate-not-stalemate")

        let result = session.attemptMove(from: TestPosition.square("b6"), to: TestPosition.square("c7"))
        #expect(result.teachingMessage == "That is stalemate. The king is not in check, so the game is a draw.")
        #expect(!session.didSucceed)
    }

    @Test func pawnCannotCaptureStraightAhead() {
        let session = makeSession(LessonCatalog.pawn)
        completeCurrent(session)
        completeCurrent(session)
        completeCurrent(session)
        #expect(session.currentStep.id == "pawn-capture")

        let result = session.attemptMove(from: TestPosition.square("e4"), to: TestPosition.square("e5"))
        #expect(result.teachingMessage == "Pawns capture diagonally, not straight ahead.")
    }

    @Test func protectedPawnIsNotAKingCapture() {
        let session = makeSession(LessonCatalog.king)
        completeCurrent(session)
        completeCurrent(session)
        completeCurrent(session)
        #expect(session.currentStep.id == "king-protected")

        let result = session.attemptMove(from: TestPosition.square("e4"), to: TestPosition.square("d5"))
        #expect(result.teachingMessage == "That piece is protected. The king cannot take it.")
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
