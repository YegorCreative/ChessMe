import Foundation

nonisolated enum PlayMode: String, Equatable, Hashable, Sendable {
    case passAndPlay
    case table
    case vsComputer
}

nonisolated enum BoardOrientationPreference: String, CaseIterable, Identifiable, Sendable {
    case flipEachTurn
    case whiteFixed
    case blackFixed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .flipEachTurn: return "Flip each turn"
        case .whiteFixed: return "White stays here"
        case .blackFixed: return "Black stays here"
        }
    }

    var summary: String {
        switch self {
        case .flipEachTurn: return "Each player sees the board from their side."
        case .whiteFixed: return "White remains at the bottom."
        case .blackFixed: return "Black remains at the bottom."
        }
    }
}

nonisolated struct PlayConfiguration: Equatable, Hashable, Sendable {
    var mode: PlayMode
    var orientation: BoardOrientationPreference
    var white: ChessParticipant
    var black: ChessParticipant
    var humanColor: ChessPieceColor
    var computerStrength: ComputerStrength
    var timeControl: TimeControl? = nil

    static let passAndPlay = PlayConfiguration(
        mode: .passAndPlay,
        orientation: .flipEachTurn,
        white: .human,
        black: .human,
        humanColor: .white,
        computerStrength: .casual
    )

    static let table = PlayConfiguration(
        mode: .table,
        orientation: .whiteFixed,
        white: .human,
        black: .human,
        humanColor: .white,
        computerStrength: .casual
    )

    static func vsComputer(
        humanColor: ChessPieceColor = .white,
        strength: ComputerStrength = .casual
    ) -> PlayConfiguration {
        PlayConfiguration(
            mode: .vsComputer,
            orientation: humanColor == .white ? .whiteFixed : .blackFixed,
            white: humanColor == .white ? .human : .computer,
            black: humanColor == .black ? .human : .computer,
            humanColor: humanColor,
            computerStrength: strength
        )
    }

    func participant(for color: ChessPieceColor) -> ChessParticipant {
        color == .white ? white : black
    }

    var isLocalTwoPlayer: Bool {
        white == .human && black == .human
    }

    var showsManualFlip: Bool {
        mode == .vsComputer
    }

    var showsOrientationMenu: Bool {
        mode == .passAndPlay
    }

    var hidesNavigationChrome: Bool {
        mode == .table
    }
}

nonisolated enum ComputerStrength: String, CaseIterable, Identifiable, Sendable {
    case learning
    case casual
    case challenging
    case expert

    var id: String { rawValue }

    var title: String {
        switch self {
        case .learning: return "Learning"
        case .casual: return "Casual"
        case .challenging: return "Challenging"
        case .expert: return "Expert"
        }
    }

    var summary: String {
        switch self {
        case .learning: return "Patient. Lets ideas breathe."
        case .casual: return "A friendly game after dinner."
        case .challenging: return "Asks you to be accurate."
        case .expert: return "Serious, uncompromising play."
        }
    }

    var searchProfile: ChessSearch.Profile {
        switch self {
        case .learning:
            return ChessSearch.Profile(maxDepth: 2, timeLimit: .milliseconds(250), tolerance: 90)
        case .casual:
            return ChessSearch.Profile(maxDepth: 3, timeLimit: .milliseconds(600), tolerance: 35)
        case .challenging:
            return ChessSearch.Profile(maxDepth: 4, timeLimit: .milliseconds(1200), tolerance: 10)
        case .expert:
            return ChessSearch.Profile(maxDepth: 5, timeLimit: .milliseconds(2000), tolerance: 0)
        }
    }

    /// Intended Stockfish Skill Level (0...20) once the engine is integrated.
    var intendedSkillLevel: Int {
        switch self {
        case .learning: return 3
        case .casual: return 8
        case .challenging: return 15
        case .expert: return 20
        }
    }

    /// Intended UCI_Elo once the engine is integrated.
    var intendedUCIElo: Int {
        switch self {
        case .learning: return 1100
        case .casual: return 1500
        case .challenging: return 2000
        case .expert: return 2800
        }
    }
}
