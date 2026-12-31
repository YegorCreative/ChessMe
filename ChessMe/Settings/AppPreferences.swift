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

enum BoardTheme: String, CaseIterable, Identifiable {
    case classic
    case ceramic
    case lowPoly
    case sculptural
    case filigree
    case toyFriends

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "Classic Wood & Green"
        case .ceramic: return "Ceramic Tile & Orange"
        case .lowPoly: return "Concrete & Slate"
        case .sculptural: return "Dark Gloss"
        case .filigree: return "Marble & Inlay"
        case .toyFriends: return "Soft Pastel & Mint"
        }
    }

    static func migrated(from raw: String?) -> BoardTheme? {
        guard let raw else { return nil }
        return BoardTheme(rawValue: raw)
    }
}

enum PieceTheme: String, CaseIterable, Identifiable {
    case classic
    case ceramic
    case lowPoly
    case sculptural
    case filigree
    case toyFriends

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "Classic"
        case .ceramic: return "Painted Ceramic"
        case .lowPoly: return "Low-Poly"
        case .sculptural: return "Sculptural"
        case .filigree: return "Carved Filigree"
        case .toyFriends: return "Toy Friends"
        }
    }

    var summary: String {
        switch self {
        case .classic: return "Staunton vectors. Crisp and familiar."
        case .ceramic: return "Glossy glazed ceramic with bold checks, dots, and orange."
        case .lowPoly: return "Matte faceted geometric ivory and charcoal."
        case .sculptural: return "Sleek satin curves with organic cut-outs."
        case .filigree: return "Ornate carved ivory and walnut with dragon knights."
        case .toyFriends: return "Chunky original woodland vinyl characters on colored bases."
        }
    }

    var assetPrefix: String? {
        switch self {
        case .classic: return nil
        case .ceramic: return "ceramic"
        case .lowPoly: return "lowpoly"
        case .sculptural: return "sculptural"
        case .filigree: return "filigree"
        case .toyFriends: return "toy"
        }
    }

    var defaultBoardTheme: BoardTheme {
        switch self {
        case .classic: return .classic
        case .ceramic: return .ceramic
        case .lowPoly: return .lowPoly
        case .sculptural: return .sculptural
        case .filigree: return .filigree
        case .toyFriends: return .toyFriends
        }
    }

    func assetName(for type: ChessPieceType, color: ChessPieceColor) -> String? {
        guard let prefix = assetPrefix else { return nil }
        let colorCode = color == .white ? "w" : "b"
        let pieceCode: String
        switch type {
        case .king: pieceCode = "K"
        case .queen: pieceCode = "Q"
        case .rook: pieceCode = "R"
        case .bishop: pieceCode = "B"
        case .knight: pieceCode = "N"
        case .pawn: pieceCode = "P"
        }
        return "\(prefix)_\(colorCode)\(pieceCode)"
    }

    /// Safely migrates legacy theme raw values (royal, adventure, heroes, world) to .classic.
    static func migrated(from raw: String?) -> PieceTheme {
        guard let raw else { return .classic }
        return PieceTheme(rawValue: raw) ?? .classic
    }
}

private struct PieceThemeKey: EnvironmentKey {
    static let defaultValue = PieceTheme.classic
}

private struct BoardThemeKey: EnvironmentKey {
    static let defaultValue = BoardTheme.classic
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

    var boardTheme: BoardTheme {
        get { self[BoardThemeKey.self] }
        set { self[BoardThemeKey.self] = newValue }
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
        didSet {
            commit(Keys.pieceTheme, pieceTheme.rawValue)
            if !isApplyingCloud {
                let matchingBoard = pieceTheme.defaultBoardTheme
                if boardTheme != matchingBoard {
                    boardTheme = matchingBoard
                }
            }
        }
    }

    @Published var boardTheme: BoardTheme {
        didSet { commit(Keys.boardTheme, boardTheme.rawValue) }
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
        let migratedPieceTheme = PieceTheme.migrated(from: defaults.string(forKey: Keys.pieceTheme))
        pieceTheme = migratedPieceTheme
        boardTheme = BoardTheme.migrated(from: defaults.string(forKey: Keys.boardTheme))
            ?? migratedPieceTheme.defaultBoardTheme
    }

    func applyCloud(_ record: ChessCloudRecord) {
        isApplyingCloud = true
        textSize = ChessTextSize(rawValue: record.textSize) ?? textSize
        boldText = record.boldText
        highContrastBoard = record.highContrastBoard
        showCoordinates = record.showCoordinates
        hapticsEnabled = record.hapticsEnabled
        reduceMotion = record.reduceMotion
        let resolvedPiece = PieceTheme.migrated(from: record.pieceTheme)
        pieceTheme = resolvedPiece
        boardTheme = BoardTheme.migrated(from: record.boardTheme) ?? resolvedPiece.defaultBoardTheme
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
        static let boardTheme = "chess.boardTheme"
    }
}
