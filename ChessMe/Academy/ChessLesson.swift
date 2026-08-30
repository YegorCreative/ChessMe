import Foundation

struct ChessLesson: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let isAuthored: Bool
    let steps: [LessonStep]
}

struct LessonStep: Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let coaching: String
    let position: GameState
    let movablePiece: ChessPosition
    let objective: LessonObjective
    let successMessage: String
    let hints: [LessonHint]
}

enum LessonObjective: Hashable, Sendable {
    case anyLegalMove
    case landOn([ChessPosition])
    case capture(ChessPosition)
}

struct LessonHint: Hashable, Sendable {
    let text: String
    let highlightSquares: [ChessPosition]
}

enum LessonAttempt: Equatable {
    case correct(Move)
    case teaching(String)
    case ignored
}

struct AcademyPathway: Sendable {
    let title: String
    let lessons: [ChessLesson]

    var authoredLessons: [ChessLesson] {
        lessons.filter(\.isAuthored)
    }
}

extension LessonObjective {
    func goalSquares(in state: GameState, from origin: ChessPosition, engine: ChessEngine) -> [ChessPosition] {
        switch self {
        case .anyLegalMove:
            return engine.legalMoves(from: origin, in: state).map(\.to)
        case .landOn(let squares):
            return squares
        case .capture(let square):
            return [square]
        }
    }
}
