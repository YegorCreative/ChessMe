import SwiftUI

extension View {
    func chessPrimaryText() -> some View {
        modifier(ChessInkModifier(supporting: false))
    }

    func chessSupportingText() -> some View {
        modifier(ChessInkModifier(supporting: true))
    }

    func chessGlassCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(ChessFrostedSurface(cornerRadius: cornerRadius))
    }

    func chessGlassInteractive(cornerRadius: CGFloat = 20) -> some View {
        modifier(ChessFrostedSurface(cornerRadius: cornerRadius))
    }

    func chessGlassCapsule() -> some View {
        glassEffect(.regular.interactive(), in: .capsule)
    }

    func chessSelectionStroke(isSelected: Bool, cornerRadius: CGFloat = 18) -> some View {
        overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(ChessTheme.accent, lineWidth: 1.8)
                    .allowsHitTesting(false)
            }
        }
    }

    func chessNavigationStyle() -> some View {
        self
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.hidden, for: .navigationBar)
            .tint(.white)
    }
}

private struct ChessFrostedSurface: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                ZStack {
                    if reduceTransparency {
                        shape.fill(ChessTheme.deepTeal)
                    } else {
                        shape.fill(.ultraThinMaterial).opacity(0.45)
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.21),
                                    Color(chessHex: 0x026272).opacity(0.32)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                }
                .shadow(color: Color(chessHex: 0x01242C).opacity(0.25), radius: 14, x: 0, y: 8)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(contrast == .increased ? 0.85 : 0.40),
                            Color.white.opacity(contrast == .increased ? 0.65 : 0.10)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            }
    }
}

struct ChessPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressBody(configuration: configuration)
    }

    private struct PressBody: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.chessReduceMotion) private var reduceMotion
        @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

        var body: some View {
            let reduced = reduceMotion || systemReduceMotion
            configuration.label
                .scaleEffect(configuration.isPressed && !reduced ? 0.97 : 1)
                .opacity(configuration.isPressed ? 0.88 : 1)
                .animation(reduced ? nil : .spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
        }
    }
}

private struct ChessInkModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let supporting: Bool

    func body(content: Content) -> some View {
        content.foregroundStyle(
            supporting
                ? ChessTheme.supportingInk(for: colorScheme)
                : ChessTheme.primaryInk(for: colorScheme)
        )
    }
}
