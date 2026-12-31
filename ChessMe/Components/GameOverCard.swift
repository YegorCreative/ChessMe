import SwiftUI

struct GameOverCard: View {
    let status: GameStatus
    let onNewGame: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text(status.resultTitle)
                .font(.system(.title2, design: .serif).weight(.semibold))
                .foregroundStyle(.primary)

            if let detail = status.resultDetail {
                Text(detail)
                    .font(.headline)
                    .chessSupportingText()
            }

            Button("New Game", action: onNewGame)
                .buttonStyle(.glassProminent)
                .controlSize(.large)

            Button("Review board", action: onDismiss)
                .buttonStyle(.glass)
        }
        .padding(24)
        .frame(maxWidth: 320)
        .chessGlassCard(cornerRadius: 28)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}
