import SwiftUI

struct PlayerBarView: View {
    let name: String
    var detail: String? = nil
    let color: ChessPieceColor
    let isToMove: Bool
    var isThinking: Bool = false
    let captured: [ChessPieceType]
    let materialAdvantage: Int
    var isCompact: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color == .white
                    ? ChessTheme.whitePieceFill(for: colorScheme)
                    : ChessTheme.blackPieceFill(for: colorScheme))
                .overlay {
                    Circle().strokeBorder(
                        isToMove || isThinking ? ChessTheme.accent : Color.primary.opacity(0.2),
                        lineWidth: isToMove || isThinking ? 2 : 0.8
                    )
                }
                .frame(width: isCompact ? 10 : 12, height: isCompact ? 10 : 12)

            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(isCompact ? .subheadline.weight(.semibold) : .headline)
                    .chessPrimaryText()
                    .lineLimit(1)

                if !isCompact, let statusText {
                    Text(statusText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(isThinking || isToMove ? ChessTheme.accent : ChessTheme.supportingInk(for: colorScheme))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 6)

            if isThinking {
                ProgressView()
                    .controlSize(.small)
            }

            HStack(spacing: 1) {
                ForEach(Array(captured.prefix(10).enumerated()), id: \.offset) { _, type in
                    ChessPieceView(type: type, color: color.nextTurn)
                        .frame(width: isCompact ? 11 : 13, height: isCompact ? 14 : 16)
                }

                if materialAdvantage > 0 {
                    Text("+\(materialAdvantage)")
                        .font(.caption.weight(.semibold))
                        .chessSupportingText()
                        .padding(.leading, 4)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, isCompact ? 7 : 8)
        .chessGlassCard(cornerRadius: isCompact ? 16 : 18)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private var statusText: String? {
        if isThinking {
            return "Thinking"
        }
        if isToMove {
            return detail.map { "\($0) · to move" } ?? "To move"
        }
        return detail
    }

    private var accessibilityText: String {
        var text = name
        if let detail, !name.localizedCaseInsensitiveContains(detail) {
            text += ", \(detail)"
        }
        if isThinking {
            text += ", thinking"
        } else if isToMove {
            text += ", to move"
        }
        if materialAdvantage > 0 {
            text += ", ahead \(materialAdvantage)"
        }
        if !captured.isEmpty {
            text += ", captured \(captured.map(\.rawValue).joined(separator: ", "))"
        }
        return text
    }
}
