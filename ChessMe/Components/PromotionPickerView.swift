import SwiftUI

struct PromotionPickerView: View {
    let color: ChessPieceColor
    let onChoose: (ChessPieceType) -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text("Promote")
                .font(.subheadline.weight(.semibold))
                .chessPrimaryText()

            HStack(spacing: 8) {
                ForEach(ChessPieceType.promotionTypes, id: \.self) { type in
                    Button {
                        onChoose(type)
                    } label: {
                        VStack(spacing: 4) {
                            ChessPieceView(type: type, color: color)
                                .frame(width: 46, height: 46)
                            Text(type.displayName)
                                .font(.caption2.weight(.semibold))
                                .chessPrimaryText()
                        }
                        .frame(width: 64, height: 72)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(type.displayName)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .chessGlassInteractive(cornerRadius: 22)
        .padding(.horizontal, 20)
    }
}
