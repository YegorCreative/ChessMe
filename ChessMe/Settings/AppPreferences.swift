import Combine
import SwiftUI

enum ChessTextSize: String, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: return .small
        case .medium: return .large
        case .large: return .xxxLarge
        }
    }

    /// Extra scale for the few titles that use a fixed point size.
    var titleScale: CGFloat {
        switch self {
        case .small: return 0.9
        case .medium: return 1
        case .large: return 1.18
        }
    }
}

enum PieceTheme: String, CaseIterable, Identifiable {
    case classic
    case royal
    case adventure
    case heroes
    case world

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "Classic"
        case .royal: return "Royal Court"
        case .adventure: return "Adventure"
        case .heroes: return "Heroes"
        case .world: return "World Stage"
        }
    }

    var summary: String {
        switch self {
        case .classic: return "Staunton pieces. Quiet and familiar."
        case .royal: return "Ivory and burgundy, traced in gold."
        case .adventure: return "Short carved maple and walnut."
        case .heroes: return "Cut steel and midnight."
        case .world: return "Tall matte ceramic."
        }
    }
}

private struct PieceThemeKey: EnvironmentKey {
    static let defaultValue = PieceTheme.classic
}

private struct ChessHighContrastKey: EnvironmentKey {
    static let defaultValue = false
}

private struct ShowBoardCoordinatesKey: EnvironmentKey {
    static let defaultValue = true
}

private struct ChessReduceMotionKey: EnvironmentKey {
    static let defaultValue = false
}

private struct ChessTextSizeKey: EnvironmentKey {
    static let defaultValue = ChessTextSize.medium
}

extension EnvironmentValues {
    var pieceTheme: PieceTheme {
        get { self[PieceThemeKey.self] }
        set { self[PieceThemeKey.self] = newValue }
    }

    var chessHighContrast: Bool {
        get { self[ChessHighContrastKey.self] }
        set { self[ChessHighContrastKey.self] = newValue }
    }

    var showBoardCoordinates: Bool {
        get { self[ShowBoardCoordinatesKey.self] }
        set { self[ShowBoardCoordinatesKey.self] = newValue }
    }

    var chessReduceMotion: Bool {
        get { self[ChessReduceMotionKey.self] }
        set { self[ChessReduceMotionKey.self] = newValue }
    }

    var chessTextSize: ChessTextSize {
        get { self[ChessTextSizeKey.self] }
        set { self[ChessTextSizeKey.self] = newValue }
    }
}

final class AppPreferences: ObservableObject {
    static let hapticsKey = "chess.haptics"

    var onLocalChange: (() -> Void)?

    @Published var textSize: ChessTextSize {
        didSet { commit(Keys.textSize, textSize.rawValue) }
    }

    @Published var boldText: Bool {
        didSet { commit(Keys.boldText, boldText) }
    }

    @Published var highContrastBoard: Bool {
        didSet { commit(Keys.highContrast, highContrastBoard) }
    }

    @Published var showCoordinates: Bool {
        didSet { commit(Keys.coordinates, showCoordinates) }
    }

    @Published var hapticsEnabled: Bool {
        didSet { commit(Self.hapticsKey, hapticsEnabled) }
    }

    @Published var reduceMotion: Bool {
        didSet { commit(Keys.reduceMotion, reduceMotion) }
    }

    @Published var pieceTheme: PieceTheme {
        didSet { commit(Keys.pieceTheme, pieceTheme.rawValue) }
    }

    private let defaults: UserDefaults
    private var isApplyingCloud = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let storedSize = defaults.string(forKey: Keys.textSize)
        textSize = ChessTextSize(rawValue: storedSize ?? "") ?? .medium
        boldText = defaults.bool(forKey: Keys.boldText)
        highContrastBoard = defaults.bool(forKey: Keys.highContrast)
        showCoordinates = defaults.object(forKey: Keys.coordinates) as? Bool ?? true
        if defaults.object(forKey: Self.hapticsKey) == nil {
            hapticsEnabled = true
        } else {
            hapticsEnabled = defaults.bool(forKey: Self.hapticsKey)
        }
        reduceMotion = defaults.bool(forKey: Keys.reduceMotion)
        pieceTheme = PieceTheme(rawValue: defaults.string(forKey: Keys.pieceTheme) ?? "") ?? .classic
    }

    func applyCloud(_ record: ChessCloudRecord) {
        isApplyingCloud = true
        textSize = ChessTextSize(rawValue: record.textSize) ?? textSize
        boldText = record.boldText
        highContrastBoard = record.highContrastBoard
        showCoordinates = record.showCoordinates
        hapticsEnabled = record.hapticsEnabled
        reduceMotion = record.reduceMotion
        pieceTheme = PieceTheme(rawValue: record.pieceTheme) ?? pieceTheme
        isApplyingCloud = false
    }

    private func commit(_ key: String, _ value: Any) {
        defaults.set(value, forKey: key)
        guard !isApplyingCloud else {
            return
        }
        onLocalChange?()
    }

    private enum Keys {
        static let textSize = "chess.textSize"
        static let boldText = "chess.boldText"
        static let highContrast = "chess.highContrast"
        static let coordinates = "chess.coordinates"
        static let reduceMotion = "chess.reduceMotion"
        static let pieceTheme = "chess.pieceTheme"
    }
}
