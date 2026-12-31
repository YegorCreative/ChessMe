import SwiftUI

enum ChessTheme {
    static let accent = Color(red: 0.20, green: 0.48, blue: 0.96)
    static let checkCrimson = Color(red: 0.78, green: 0.24, blue: 0.24)

    static func primaryInk(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.96, green: 0.95, blue: 0.93)
            : Color(red: 0.10, green: 0.09, blue: 0.08)
    }

    static func supportingInk(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.82, green: 0.80, blue: 0.76)
            : Color(red: 0.27, green: 0.24, blue: 0.20)
    }

    static let lastMoveGold = Color(red: 0.86, green: 0.68, blue: 0.32)

    static func lightSquare(for scheme: ColorScheme, highContrast: Bool = false) -> Color {
        if highContrast {
            return scheme == .dark
                ? Color(red: 0.93, green: 0.91, blue: 0.84)
                : Color(red: 0.98, green: 0.96, blue: 0.90)
        }
        return scheme == .dark
            ? Color(red: 0.73, green: 0.76, blue: 0.68)
            : Color(red: 0.945, green: 0.915, blue: 0.835)
    }

    static func darkSquare(for scheme: ColorScheme, highContrast: Bool = false) -> Color {
        if highContrast {
            return scheme == .dark
                ? Color(red: 0.08, green: 0.16, blue: 0.12)
                : Color(red: 0.12, green: 0.28, blue: 0.20)
        }
        return scheme == .dark
            ? Color(red: 0.24, green: 0.36, blue: 0.30)
            : Color(red: 0.36, green: 0.50, blue: 0.40)
    }

    static func frameFill(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.14, green: 0.11, blue: 0.09)
            : Color(red: 0.29, green: 0.20, blue: 0.14)
    }

    static func frameStroke(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.12)
            : Color.white.opacity(0.16)
    }

    static func coordinate(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.95, green: 0.90, blue: 0.80)
            : Color(red: 0.98, green: 0.94, blue: 0.86)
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

    var body: some View {
        ZStack {
            MeshGradient(width: 3, height: 3, points: points, colors: colors)

            RadialGradient(
                colors: [
                    .clear,
                    Color.black.opacity(colorScheme == .dark ? 0.42 : 0.08),
                ],
                center: .center,
                startRadius: 180,
                endRadius: 720
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(colorScheme == .dark ? 0.05 : 0.28),
                    .clear,
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
    }

    private var points: [SIMD2<Float>] {
        [
            SIMD2(0, 0), SIMD2(0.5, 0), SIMD2(1, 0),
            SIMD2(0, 0.5), SIMD2(0.5, 0.45), SIMD2(1, 0.5),
            SIMD2(0, 1), SIMD2(0.5, 1), SIMD2(1, 1),
        ]
    }

    private var colors: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 0.10, green: 0.11, blue: 0.10),
                Color(red: 0.16, green: 0.22, blue: 0.18),
                Color(red: 0.20, green: 0.15, blue: 0.10),
                Color(red: 0.08, green: 0.10, blue: 0.09),
                Color(red: 0.13, green: 0.15, blue: 0.13),
                Color(red: 0.15, green: 0.12, blue: 0.09),
                Color(red: 0.07, green: 0.09, blue: 0.08),
                Color(red: 0.12, green: 0.16, blue: 0.13),
                Color(red: 0.11, green: 0.09, blue: 0.07),
            ]
        }

        return [
            Color(red: 0.97, green: 0.95, blue: 0.91),
            Color(red: 0.90, green: 0.94, blue: 0.88),
            Color(red: 0.96, green: 0.90, blue: 0.78),
            Color(red: 0.94, green: 0.91, blue: 0.86),
            Color(red: 0.98, green: 0.96, blue: 0.93),
            Color(red: 0.89, green: 0.93, blue: 0.88),
            Color(red: 0.91, green: 0.84, blue: 0.74),
            Color(red: 0.90, green: 0.93, blue: 0.88),
            Color(red: 0.86, green: 0.83, blue: 0.76),
        ]
    }
}
