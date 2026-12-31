import SwiftUI

struct MovePlaybackControls: View {
    @ObservedObject var viewModel: GameViewModel
    var compact = false

    private var count: Int { viewModel.game.playedMoves.count }

    var body: some View {
        HStack(spacing: compact ? 0 : 2) {
            control("Start of game", icon: "backward.end.fill",
                    enabled: viewModel.canReview && (!viewModel.isReviewing || viewModel.playbackPly > 0),
                    action: viewModel.reviewStart)
            control("Previous move", icon: "chevron.left",
                    enabled: viewModel.canReview && viewModel.playbackPly > 0,
                    action: viewModel.reviewBack)

            Slider(
                value: Binding(
                    get: { Double(viewModel.playbackPly) },
                    set: { value in
                        let ply = min(max(Int(value.rounded()), 0), count)
                        if ply != viewModel.reviewPly {
                            viewModel.review(at: ply)
                        }
                    }
                ),
                in: 0...Double(max(1, count))
            )
            .tint(ChessTheme.accent)
            .disabled(!viewModel.canReview)
            .padding(.horizontal, compact ? 2 : 6)
            .accessibilityLabel("Game position")
            .accessibilityValue(viewModel.isReviewing
                ? viewModel.reviewTitle + ", " + viewModel.reviewDetail
                : "Current position")

            control("Next move", icon: "chevron.right",
                    enabled: viewModel.canReview && viewModel.isReviewing && viewModel.playbackPly < count,
                    action: viewModel.reviewForward)
            control("End of game", icon: "forward.end.fill",
                    enabled: viewModel.canReview && viewModel.isReviewing && viewModel.playbackPly < count,
                    action: viewModel.reviewEnd)
        }
        .padding(.horizontal, compact ? 2 : 6)
        .frame(minHeight: compact ? 36 : 44)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ChessTheme.deepTeal.opacity(0.65))
        }
    }

    private func control(_ title: String, icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: compact ? 14 : 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: compact ? 34 : 44, height: compact ? 36 : 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(title)
    }
}

struct MovePlaybackBanner: View {
    @ObservedObject var viewModel: GameViewModel
    var compact = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                details
                    .fixedSize(horizontal: true, vertical: false)
                Spacer(minLength: 0)
                backButton
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.reviewTitle)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 4) {
                    Text(viewModel.reviewDetail + " · Read only")
                        .font(.caption)
                        .chessSupportingText()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    backButton
                }
            }
        }
        .padding(.horizontal, compact ? 8 : 12)
        .padding(.vertical, 5)
        .background(ChessTheme.deepTeal.opacity(0.95), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(ChessTheme.accent.opacity(0.8), lineWidth: 1.2)
                .allowsHitTesting(false)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(viewModel.reviewTitle)
                .font(compact ? .footnote.weight(.bold) : .subheadline.weight(.bold))
                .foregroundStyle(.white)
            Text(viewModel.reviewDetail + " · Read only")
                .font(.caption)
                .chessSupportingText()
        }
        .accessibilityElement(children: .combine)
    }

    private var backButton: some View {
        Button(action: viewModel.returnToLive) {
            Text("Back to live")
                .font(compact ? .caption.weight(.bold) : .footnote.weight(.bold))
                .foregroundStyle(ChessTheme.deepTeal)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, compact ? 8 : 11)
                .frame(minHeight: compact ? 30 : 34)
                .background(ChessTheme.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct PlaybackMoveButton: View {
    let text: String
    let ply: Int
    let selected: Bool
    var height: CGFloat = 28
    let onSelect: ((Int) -> Void)?

    var body: some View {
        if let onSelect, !text.isEmpty, text != "…", ply > 0 {
            Button {
                onSelect(ply)
            } label: {
                Text(text)
                    .foregroundStyle(selected ? ChessTheme.deepTeal : .white)
                    .fontWeight(selected ? .bold : .regular)
                    .padding(.horizontal, 6)
                    .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
                    .background(
                        selected ? ChessTheme.accent : Color.clear,
                        in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityHint("Shows the position after this move")
        } else {
            Text(text)
                .chessPrimaryText()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
