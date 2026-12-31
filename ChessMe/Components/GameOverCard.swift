import SwiftUI

struct GameOverCard: View {
    let status: GameStatus
    let onNewGame: () -> Void
    let onDismiss: () -> Void
    var onCoach: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            Text(status.resultTitle)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)

            if let detail = status.resultDetail {
                Text(detail)
                    .font(.headline)
                    .chessSupportingText()
            }

            Button("New Game", action: onNewGame)
                .buttonStyle(.glassProminent)
                .tint(Color(chessHex: 0x087F86))
                .controlSize(.large)

            if let onCoach {
                Button {
                    onCoach()
                } label: {
                    Label("Ask Coach about this game", systemImage: "sparkles")
                }
                .buttonStyle(.glass)
            }

            Button("Review board", action: onDismiss)
                .buttonStyle(.glass)
        }
        .padding(24)
        .frame(maxWidth: 320)
        .background(Color(chessHex: 0x034953).opacity(0.92), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .chessGlassCard(cornerRadius: 28)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}
