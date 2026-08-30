import SwiftUI

struct PlayerBarView: View {
    let name: String
    let color: ChessPieceColor
    let isToMove: Bool
    let captured: [ChessPieceType]
    let materialAdvantage: Int
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color == .white
                    ? ChessTheme.whitePieceFill(for: colorScheme)
                    : ChessTheme.blackPieceFill(for: colorScheme))
                .overlay {
                    Circle().strokeBorder(
                        isToMove ? ChessTheme.accent : Color.primary.opacity(0.18),
                        lineWidth: isToMove ? 2 : 0.8
                    )
                }
                .frame(width: 10, height: 10)

            Text(name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            HStack(spacing: 2) {
                ForEach(Array(captured.prefix(8).enumerated()), id: \.offset) { _, type in
                    ChessPieceView(type: type, color: color.nextTurn)
                        .frame(width: 11, height: 14)
                }

                if materialAdvantage > 0 {
                    Text("+\(materialAdvantage)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .chessGlassCapsule()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var text = "\(name)\(isToMove ? ", to move" : "")"
        if materialAdvantage > 0 {
            text += ", ahead \(materialAdvantage)"
        }
        if !captured.isEmpty {
            text += ", captured \(captured.map(\.rawValue).joined(separator: ", "))"
        }
        return text
    }
}
