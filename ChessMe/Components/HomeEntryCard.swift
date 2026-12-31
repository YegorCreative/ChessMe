import SwiftUI

private struct CompactHomeCardsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var compactHomeCards: Bool {
        get { self[CompactHomeCardsKey.self] }
        set { self[CompactHomeCardsKey.self] = newValue }
    }
}

struct HomeEntryCard: View {
    let title: String
    let subtitle: String
    var systemImage: String? = nil
    var footnote: String? = nil
    var showsChevron: Bool = true
    var badgeColors: [Color] = [Color(chessHex: 0x27C6C0), Color(chessHex: 0x087C93)]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.compactHomeCards) private var compact

    var body: some View {
        HStack(spacing: compact ? 10 : 14) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: compact ? 38 : 50, height: compact ? 38 : 50)
                    .background {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: badgeColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(colors: [.white.opacity(0.65), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom),
                                        lineWidth: 1
                                    )
                            }
                            .shadow(color: (badgeColors.last ?? .black).opacity(0.45), radius: 7, y: 4)
                    }
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(compact ? .headline : .title3, design: .rounded, weight: .bold))
                    .chessPrimaryText()
                    .minimumScaleFactor(0.8)
                Text(subtitle)
                    .font(.subheadline)
                    .chessSupportingText()
                    .fixedSize(horizontal: false, vertical: true)
                if let footnote {
                    Text(footnote)
                        .font(.caption.weight(.medium))
                        .chessSupportingText()
                }
            }
            Spacer(minLength: 4)
            if showsChevron && !compact && !dynamicTypeSize.isAccessibilitySize {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.10), in: Circle())
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, compact ? 12 : 16)
        .padding(.vertical, compact ? 10 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .chessGlassInteractive(cornerRadius: 24)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

struct HomeSectionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(.footnote, design: .rounded, weight: .bold))
            .chessSupportingText()
            .textCase(.uppercase)
            .tracking(1.4)
            .accessibilityAddTraits(.isHeader)
    }
}
