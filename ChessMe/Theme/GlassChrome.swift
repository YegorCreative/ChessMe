import SwiftUI

extension View {
    func chessGlassCard(cornerRadius: CGFloat = 20) -> some View {
        glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
    }

    func chessGlassInteractive(cornerRadius: CGFloat = 20) -> some View {
        glassEffect(.regular.interactive(), in: .rect(cornerRadius: cornerRadius))
    }

    func chessGlassCapsule() -> some View {
        glassEffect(.regular.interactive(), in: .capsule)
    }
}
