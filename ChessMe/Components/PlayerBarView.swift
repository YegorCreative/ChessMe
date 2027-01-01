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
    var clockTime: Double? = nil
    var clockActive: Bool = false

    @Environment(\.colorScheme) private var colorScheme

    private var active: Bool { clockActive || isToMove || isThinking }

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color == .white
                        ? ChessTheme.whitePieceFill(for: colorScheme)
                        : ChessTheme.blackPieceFill(for: colorScheme))
                Circle()
                    .strokeBorder(
                        active ? ChessTheme.accent : Color.white.opacity(0.55),
                        lineWidth: active ? 2 : 1
                    )
            }
            .frame(width: isCompact ? 12 : 16, height: isCompact ? 12 : 16)

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(isCompact ? .subheadline.weight(.semibold) : .system(.headline, design: .rounded))
                    .chessPrimaryText()
                    .lineLimit(1)
                if !isCompact {
                    // Always reserve the status line so "Thinking" / "To move"
                    // appearing or disappearing never changes the card height.
                    Text(statusText ?? " ")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(active ? ChessTheme.accent : ChessTheme.supportingInk(for: colorScheme))
                        .lineLimit(1)
                        .opacity(statusText == nil ? 0 : 1)
                        .accessibilityHidden(statusText == nil)
                }
            }
            .layoutPriority(2)

            Spacer(minLength: 4)

            // Kept in the layout at all times (only faded) so the spinner
            // cannot change the card's size while the computer thinks.
            ProgressView()
                .controlSize(.small)
                .tint(.white)
                .opacity(isThinking ? 1 : 0)
                .accessibilityHidden(!isThinking)

            if !captured.isEmpty || materialAdvantage > 0 {
                HStack(spacing: 0) {
                    ForEach(Array(captured.prefix(clockTime == nil ? 10 : 4).enumerated()), id: \.offset) { _, type in
                        ChessPieceView(type: type, color: color.nextTurn)
                            .frame(width: isCompact ? 15 : 18, height: isCompact ? 15 : 18)
                    }
                    if clockTime != nil && captured.count > 4 {
                        Text("…")
                            .font(.caption)
                            .chessSupportingText()
                    }
                    if materialAdvantage > 0 {
                        Text("+\(materialAdvantage)")
                            .font(.caption.weight(.semibold))
                            .chessSupportingText()
                            .padding(.leading, 4)
                    }
                }
                .lineLimit(1)
            }

            if let clockTime {
                HStack(spacing: 5) {
                    Image(systemName: "timer")
                        .font(.system(size: isCompact ? 11 : 13, weight: .bold))
                    Text(ChessClock.format(clockTime))
                        .font(.system(isCompact ? .title3 : .title2, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .foregroundStyle(clockForeground(clockTime))
                .padding(.horizontal, isCompact ? 9 : 12)
                .frame(minWidth: isCompact ? 78 : 94, minHeight: isCompact ? 32 : 40)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(clockBackground(clockTime))
                }
                .fixedSize(horizontal: true, vertical: false)
                .layoutPriority(3)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, isCompact ? 5 : 8)
        .chessGlassCard(cornerRadius: isCompact ? 16 : 18)
        .overlay {
            if clockTime != nil && clockActive {
                RoundedRectangle(cornerRadius: isCompact ? 16 : 18, style: .continuous)
                    .strokeBorder(ChessTheme.accent.opacity(0.8), lineWidth: 1.5)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private func clockForeground(_ time: Double) -> Color {
        if time < 10 { return Color(chessHex: 0xFF7777) }
        return clockActive ? ChessTheme.deepTeal : .white
    }

    private func clockBackground(_ time: Double) -> Color {
        if time < 10 { return Color(chessHex: 0x571D2A) }
        return clockActive ? Color(chessHex: 0xE9FFFB) : Color.black.opacity(0.18)
    }

    private var statusText: String? {
        if isThinking { return "Thinking" }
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
        if let clockTime {
            text += ", \(ChessClock.format(clockTime)) remaining"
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
