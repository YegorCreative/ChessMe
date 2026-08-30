import SwiftUI

enum ChessTheme {
    static let accent = Color(red: 0.20, green: 0.48, blue: 0.96)
    static let checkCrimson = Color(red: 0.78, green: 0.24, blue: 0.24)

    static func lightSquare(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.455, green: 0.468, blue: 0.488)
            : Color(red: 0.958, green: 0.954, blue: 0.946)
    }

    static func darkSquare(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.262, green: 0.274, blue: 0.294)
            : Color(red: 0.678, green: 0.702, blue: 0.732)
    }

    static func frameFill(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.145, green: 0.150, blue: 0.160)
            : Color(red: 0.940, green: 0.942, blue: 0.948)
    }

    static func frameStroke(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.10)
            : Color.black.opacity(0.07)
    }

    static func coordinate(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.34)
            : Color.black.opacity(0.28)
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
        if scheme == .dark {
            return Color.white.opacity(isLightSquare ? 0.08 : 0.06)
        }
        return Color.black.opacity(isLightSquare ? 0.055 : 0.07)
    }
}

struct TableAtmosphere: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            colorScheme == .dark
                ? Color(red: 0.09, green: 0.09, blue: 0.10)
                : Color(red: 0.988, green: 0.988, blue: 0.990)

            RadialGradient(
                colors: [
                    Color.white.opacity(colorScheme == .dark ? 0.045 : 0.55),
                    .clear,
                ],
                center: .top,
                startRadius: 0,
                endRadius: 520
            )
        }
        .ignoresSafeArea()
    }
}
