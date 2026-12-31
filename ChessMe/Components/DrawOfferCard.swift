import SwiftUI

struct DrawOfferCard: View {
    let from: ChessPieceColor
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text(from == .white ? "White offers a draw" : "Black offers a draw")
                .font(.headline)
                .chessPrimaryText()
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button("Decline", action: onDecline)
                    .buttonStyle(.glass)
                Button("Accept", action: onAccept)
                    .buttonStyle(.glassProminent)
                        .tint(Color(chessHex: 0x087F86))
            }
        }
        .padding(22)
        .frame(maxWidth: 300)
        .chessGlassCard(cornerRadius: 24)
    }
}
