import SwiftUI

enum ChessTheme {
    static let accent = Color(chessHex: 0x9AF5EB)
    static let deepTeal = Color(chessHex: 0x03444E)
    static let boardAccent = Color(chessHex: 0x087F91)
    static let checkCrimson = Color(red: 0.78, green: 0.24, blue: 0.24)

    static func primaryInk(for scheme: ColorScheme) -> Color {
        .white
    }
    static func supportingInk(for scheme: ColorScheme) -> Color {
        Color(chessHex: 0xD5EFED)
    }
    static let lastMoveGold = Color(red: 0.86, green: 0.68, blue: 0.32)

    static func lightSquare(
        for scheme: ColorScheme,
        boardTheme: BoardTheme = .classic,
        highContrast: Bool = false
    ) -> Color {
        if highContrast {
            return scheme == .dark
                ? Color(red: 0.93, green: 0.91, blue: 0.84)
                : Color(red: 0.98, green: 0.96, blue: 0.90)
        }
        switch boardTheme {
        case .classic:
            return scheme == .dark
                ? Color(red: 0.882, green: 0.875, blue: 0.753)
                : Color(red: 0.925, green: 0.886, blue: 0.776)
        case .ceramic:
            return Color(red: 0.925, green: 0.878, blue: 0.769)
        case .lowPoly:
            return Color(red: 0.827, green: 0.855, blue: 0.875)
        case .sculptural:
            return Color(red: 0.773, green: 0.820, blue: 0.863)
        case .filigree:
            return Color(red: 0.878, green: 0.804, blue: 0.690)
        case .toyFriends:
            return Color(red: 0.941, green: 0.878, blue: 0.749)
        }
    }

    static func darkSquare(
        for scheme: ColorScheme,
        boardTheme: BoardTheme = .classic,
        highContrast: Bool = false
    ) -> Color {
        if highContrast {
            return scheme == .dark
                ? Color(red: 0.08, green: 0.16, blue: 0.12)
                : Color(red: 0.12, green: 0.28, blue: 0.20)
        }
        switch boardTheme {
        case .classic:
            return scheme == .dark
                ? Color(red: 0.396, green: 0.529, blue: 0.416)
                : Color(red: 0.424, green: 0.573, blue: 0.388)
        case .ceramic:
            return Color(red: 0.341, green: 0.569, blue: 0.549)
        case .lowPoly:
            return Color(red: 0.357, green: 0.455, blue: 0.537)
        case .sculptural:
            return Color(red: 0.384, green: 0.475, blue: 0.569)
        case .filigree:
            return Color(red: 0.506, green: 0.396, blue: 0.306)
        case .toyFriends:
            return Color(red: 0.306, green: 0.529, blue: 0.580)
        }
    }

    static func frameFill(for scheme: ColorScheme, boardTheme: BoardTheme = .classic) -> Color {
        switch boardTheme {
        case .classic:
            return scheme == .dark
                ? Color(red: 0.14, green: 0.11, blue: 0.09)
                : Color(red: 0.29, green: 0.20, blue: 0.14)
        case .ceramic:
            return Color(red: 0.87, green: 0.41, blue: 0.11)
        case .lowPoly:
            return Color(red: 0.47, green: 0.50, blue: 0.53)
        case .sculptural:
            return Color(red: 0.07, green: 0.10, blue: 0.15)
        case .filigree:
            return Color(red: 0.31, green: 0.20, blue: 0.13)
        case .toyFriends:
            return Color(red: 0.58, green: 0.82, blue: 0.75)
        }
    }

    static func frameStroke(for scheme: ColorScheme, boardTheme: BoardTheme = .classic) -> Color {
        switch boardTheme {
        case .filigree:
            return Color(red: 0.80, green: 0.68, blue: 0.44).opacity(0.65)
        case .ceramic:
            return Color.white.opacity(0.24)
        case .toyFriends:
            return Color(red: 0.32, green: 0.56, blue: 0.50).opacity(0.30)
        default:
            return scheme == .dark
                ? Color.white.opacity(0.12)
                : Color.white.opacity(0.16)
        }
    }

    static func coordinate(for scheme: ColorScheme, boardTheme: BoardTheme = .classic) -> Color {
        switch boardTheme {
        case .toyFriends:
            return Color(red: 0.14, green: 0.32, blue: 0.29)
        case .ceramic:
            return Color.white
        case .sculptural:
            return Color(red: 0.78, green: 0.84, blue: 0.90)
        case .filigree:
            return Color(red: 0.95, green: 0.89, blue: 0.76)
        default:
            return scheme == .dark
                ? Color(red: 0.95, green: 0.90, blue: 0.80)
                : Color(red: 0.98, green: 0.94, blue: 0.86)
        }
    }

    static func whitePieceFill(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.94, green: 0.94, blue: 0.935)
            : Color(red: 0.998, green: 0.997, blue: 0.992)
    }

    static func whitePieceStroke(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.62, green: 0.63, blue: 0.65)
            : Color(red: 0.27, green: 0.28, blue: 0.31)
    }

    static func blackPieceFill(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.05, green: 0.05, blue: 0.055)
            : Color(red: 0.145, green: 0.148, blue: 0.155)
    }

    static func blackPieceStroke(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.52, green: 0.53, blue: 0.55)
            : Color(red: 0.05, green: 0.05, blue: 0.06)
    }

    static func lastMoveFill(isLightSquare: Bool, scheme: ColorScheme) -> Color {
        lastMoveGold.opacity(scheme == .dark
            ? (isLightSquare ? 0.34 : 0.42)
            : (isLightSquare ? 0.42 : 0.34))
    }
}

struct TableAtmosphere: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.chessSystemScheme) private var systemScheme

    private var dark: Bool { (systemScheme ?? colorScheme) == .dark }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: dark
                        ? [Color(chessHex: 0x075D64), Color(chessHex: 0x03434D), Color(chessHex: 0x022831)]
                        : [Color(chessHex: 0x087F86), Color(chessHex: 0x03616D), Color(chessHex: 0x033D4C)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(chessHex: 0x42E0DC).opacity(dark ? 0.24 : 0.32), .clear],
                    center: UnitPoint(x: 0.12, y: 0.12),
                    startRadius: 0,
                    endRadius: max(geometry.size.width, geometry.size.height) * 0.62
                )
                RadialGradient(
                    colors: [Color(chessHex: 0x148FAE).opacity(dark ? 0.16 : 0.25), .clear],
                    center: UnitPoint(x: 1.0, y: 0.72),
                    startRadius: 0,
                    endRadius: max(geometry.size.width, geometry.size.height) * 0.55
                )
                LinearGradient(
                    colors: [.clear, Color(chessHex: 0x012C36).opacity(0.28)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension Color {
    init(chessHex: UInt32) {
        self.init(
            .sRGB,
            red: Double((chessHex >> 16) & 0xFF) / 255,
            green: Double((chessHex >> 8) & 0xFF) / 255,
            blue: Double(chessHex & 0xFF) / 255,
            opacity: 1
        )
    }
}

private struct ChessSystemSchemeKey: EnvironmentKey {
    static let defaultValue: ColorScheme? = nil
}

extension EnvironmentValues {
    var chessSystemScheme: ColorScheme? {
        get { self[ChessSystemSchemeKey.self] }
        set { self[ChessSystemSchemeKey.self] = newValue }
    }
}
