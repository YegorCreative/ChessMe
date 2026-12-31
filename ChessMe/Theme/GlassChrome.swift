import SwiftUI

extension View {
    func chessPrimaryText() -> some View {
        modifier(ChessInkModifier(supporting: false))
    }

    func chessSupportingText() -> some View {
        modifier(ChessInkModifier(supporting: true))
    }

    func chessGlassCard(cornerRadius: CGFloat = 20) -> some View {
        glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
    }

    func chessGlassInteractive(cornerRadius: CGFloat = 20) -> some View {
        glassEffect(.regular.interactive(), in: .rect(cornerRadius: cornerRadius))
    }

    func chessGlassCapsule() -> some View {
        glassEffect(.regular.interactive(), in: .capsule)
    }

    func chessSelectionStroke(isSelected: Bool, cornerRadius: CGFloat = 18) -> some View {
        overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(ChessTheme.accent, lineWidth: 1.5)
            }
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
