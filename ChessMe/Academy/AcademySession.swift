import Foundation
import Combine

final class AcademySession: ObservableObject {
    let lesson: ChessLesson

    @Published private(set) var stepIndex: Int
    @Published private(set) var state: GameState
    @Published private(set) var selectedPosition: ChessPosition?
    @Published private(set) var lastMove: Move?
    @Published private(set) var feedback: String?
    @Published private(set) var didSucceed: Bool
    @Published private(set) var hintLevel: Int
    @Published private(set) var isLessonComplete: Bool

    private let engine: ChessEngine
    private let progress: AcademyProgressStore

    init(
        lesson: ChessLesson,
        progress: AcademyProgressStore,
        engine: ChessEngine = ChessEngine()
    ) {
        self.lesson = lesson
        self.progress = progress
        self.engine = engine
        let startIndex = progress.restoredStepIndex(for: lesson)
        let clamped = lesson.steps.indices.contains(startIndex) ? startIndex : 0
        self.stepIndex = clamped
        self.state = lesson.steps[clamped].position
        self.selectedPosition = nil
        self.lastMove = nil
        self.feedback = nil
        self.didSucceed = false
        self.hintLevel = 0
        self.isLessonComplete = progress.isCompleted(lesson.id) && clamped == 0 ? false : false
        progress.markStarted(lesson.id)
        progress.setCurrentStep(lesson.steps[clamped].id, lessonID: lesson.id)
    }

    var currentStep: LessonStep {
        lesson.steps[stepIndex]
    }

    var stepCount: Int {
        lesson.steps.count
    }

    var isLastStep: Bool {
        stepIndex == lesson.steps.count - 1
    }

    var highlightedSquares: [ChessPosition] {
        guard hintLevel > 0 else {
            return []
        }

        let hintIndex = min(hintLevel, currentStep.hints.count) - 1
        guard currentStep.hints.indices.contains(hintIndex) else {
            return []
        }
        return currentStep.hints[hintIndex].highlightSquares
    }

    var currentHintText: String? {
        guard hintLevel > 0 else {
            return nil
        }
        let hintIndex = min(hintLevel, currentStep.hints.count) - 1
        guard currentStep.hints.indices.contains(hintIndex) else {
            return nil
        }
        return currentStep.hints[hintIndex].text
    }

    var canRevealHint: Bool {
        !didSucceed && hintLevel < currentStep.hints.count
    }

    var placedPieces: [PlacedPiece] {
        var pieces: [PlacedPiece] = []
        state.board.forEachPiece { position, piece in
            pieces.append(
                PlacedPiece(id: piece.id, type: piece.type, color: piece.color, position: position)
            )
        }
        return pieces
    }

    var displaySquares: [BoardSquareDisplayModel] {
        let legal = visibleDestinations
        let highlights = Set(highlightedSquares)
        let lastMove = lastMove

        return ChessPosition.allBoardPositions.map { position in
            let piece = state.board.piece(at: position)
            let isCapture = legal.contains { $0.to == position && $0.isCapture }
            let isQuiet = legal.contains { $0.to == position && !$0.isCapture }
            return BoardSquareDisplayModel(
                position: position,
                piece: piece,
                isSelected: position == selectedPosition,
                isLastMove: lastMove.map { $0.from == position || $0.to == position } ?? false,
                isLegalDestination: isQuiet,
                isCaptureDestination: isCapture,
                isCheckedKing: false,
                isGuideHighlight: highlights.contains(position)
            )
        }
    }

    func handleTap(at position: ChessPosition) -> LessonAttempt {
        guard !didSucceed, !isLessonComplete else {
            return .ignored
        }

        if selectedPosition == position {
            selectedPosition = nil
            return .ignored
        }

        if let piece = state.board.piece(at: position), piece.color == state.sideToMove {
            selectedPosition = position
            feedback = nil
            return .ignored
        }

        guard let source = selectedPosition else {
            return .ignored
        }

        return attemptMove(from: source, to: position)
    }

    @discardableResult
    func attemptMove(from source: ChessPosition, to destination: ChessPosition) -> LessonAttempt {
        guard !didSucceed, !isLessonComplete else {
            return .ignored
        }

        let result = LessonCoach.evaluate(
            from: source,
            to: destination,
            step: currentStep,
            state: state,
            engine: engine
        )

        switch result {
        case .correct(let move):
            state = engine.apply(move, to: state)
            lastMove = move
            selectedPosition = nil
            didSucceed = true
            feedback = currentStep.successMessage
        case .teaching(let message):
            feedback = message
            if selectedPosition == nil {
                selectedPosition = source
            }
        case .ignored:
            break
        }

        return result
    }

    func selectIfTeachingPiece(at position: ChessPosition) {
        guard !didSucceed else {
            return
        }
        guard position == currentStep.movablePiece else {
            return
        }
        selectedPosition = position
    }

    func revealHint() {
        guard canRevealHint else {
            return
        }
        hintLevel += 1
    }

    func advance() {
        guard didSucceed else {
            return
        }

        if isLastStep {
            isLessonComplete = true
            progress.markCompleted(lesson.id)
            return
        }

        stepIndex += 1
        loadCurrentStep()
        progress.setCurrentStep(currentStep.id, lessonID: lesson.id)
    }

    func replay() {
        stepIndex = 0
        isLessonComplete = false
        progress.markStarted(lesson.id)
        loadCurrentStep()
        progress.setCurrentStep(currentStep.id, lessonID: lesson.id)
    }

    private func loadCurrentStep() {
        state = currentStep.position
        selectedPosition = nil
        lastMove = nil
        feedback = nil
        didSucceed = false
        hintLevel = 0
    }

    private var visibleDestinations: [Move] {
        guard hintLevel >= 2, let selectedPosition, selectedPosition == currentStep.movablePiece else {
            return []
        }

        let goals = Set(currentStep.objective.goalSquares(in: state, from: currentStep.movablePiece, engine: engine))
        return engine.legalMoves(from: selectedPosition, in: state).filter { goals.contains($0.to) }
    }
}
