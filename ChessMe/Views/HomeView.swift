import SwiftUI

struct HomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.chessReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @State private var floating = false
    @Environment(\.savedGames) private var savedGames
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 48

    private var reduced: Bool { reduceMotion || systemReduceMotion }

    var body: some View {
        ZStack {
            TableAtmosphere()

            GeometryReader { geometry in
                let size = geometry.size
                ScrollView {
                    Group {
                        if useColumns(size) {
                            HStack(alignment: size.height < 500 ? .top : .center, spacing: size.width < 1000 ? 24 : 36) {
                                VStack(alignment: .leading, spacing: size.height < 500 ? 8 : 18) {
                                    header
                                    hero(height: min(460, max(100, size.height - (size.height < 500 ? 155 : (size.height < 750 ? 170 : 250)))))
                                }
                                .frame(width: columnWidth(size, left: true))

                                VStack(alignment: .leading, spacing: size.height < 750 ? 14 : 20) {
                                    continueSection
                                    gameChoices
                                }
                                .environment(\.compactHomeCards, size.height < 500 || columnWidth(size) < 330)
                                .frame(width: columnWidth(size))
                            }
                            .frame(minHeight: max(0, size.height - (size.height < 500 ? 16 : 40)))
                            .padding(.horizontal, size.width < 900 ? 24 : 44)
                            .padding(.vertical, size.height < 500 ? 8 : 20)
                            .frame(maxWidth: 1240)
                        } else {
                            VStack(alignment: .leading, spacing: size.height < 650 ? 14 : 22) {
                                continueSection
                                header
                                hero(height: compactHeroHeight(size))
                                gameChoices
                            }
                            .padding(.horizontal, 22)
                            .padding(.top, 12)
                            .padding(.bottom, 24)
                            .frame(maxWidth: 640)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AppearanceSettingsView()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                }
                .tint(.white)
                .accessibilityLabel("Appearance and accessibility")
            }
        }
    }

    @ViewBuilder
    private var continueSection: some View {
        if let savedGames {
            ContinueGamesView(store: savedGames)
        }
    }

    private var gameChoices: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HomeSectionLabel(title: "Play")

                NavigationLink(destination: ComputerPlayView()) {
                    HomeEntryCard(
                        title: "vs Computer",
                        subtitle: "Challenge the computer.",
                        systemImage: "cpu",
                        badgeColors: [Color(chessHex: 0xFFB052), Color(chessHex: 0xE86832)]
                    )
                }
                .buttonStyle(ChessPressButtonStyle())

                NavigationLink(destination: TwoPlayerSetupView()) {
                    HomeEntryCard(
                        title: "Two Player",
                        subtitle: "Play a friend together.",
                        systemImage: "person.2.fill",
                        badgeColors: [Color(chessHex: 0x54B8FF), Color(chessHex: 0x3767DE)]
                    )
                }
                .buttonStyle(ChessPressButtonStyle())
            }

            VStack(alignment: .leading, spacing: 12) {
                HomeSectionLabel(title: "Learn")

                NavigationLink(destination: AcademyPathwayView()) {
                    HomeEntryCard(
                        title: "ChessAcademy",
                        subtitle: "Learn chess step by step.",
                        systemImage: "graduationcap.fill",
                        badgeColors: [Color(chessHex: 0xB18AFF), Color(chessHex: 0x784BD5)]
                    )
                }
                .buttonStyle(ChessPressButtonStyle())
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("ChessMe")
                .font(.system(size: titleSize, weight: .heavy, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(.white)
                .shadow(color: Color(chessHex: 0x012E37).opacity(0.28), radius: 10, y: 4)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
            Text("Make your next move.")
                .font(.system(.title3, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func columnWidth(_ size: CGSize, left: Bool = false) -> CGFloat {
        let padding: CGFloat = size.width < 900 ? 24 : 44
        let spacing: CGFloat = size.width < 1000 ? 24 : 36
        let total = max(0, min(size.width, 1240) - padding * 2 - spacing)
        let leftFraction: CGFloat = size.width < 800 ? 0.40 : 0.5
        return total * (left ? leftFraction : 1 - leftFraction)
    }

    private func useColumns(_ size: CGSize) -> Bool {
        if dynamicTypeSize.isAccessibilitySize { return false }
        return (size.width > size.height && size.width >= 560)
            || (size.width >= 700 && horizontalSizeClass == .regular)
    }

    private func compactHeroHeight(_ size: CGSize) -> CGFloat {
        if dynamicTypeSize.isAccessibilitySize { return 160 }
        if savedGames?.latestActive != nil {
            return min(260, max(130, size.height * 0.23))
        }
        return min(320, max(150, size.height * 0.31))
    }

    private func hero(height: CGFloat) -> some View {
        Color.clear
            .frame(minWidth: 0, maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                GeometryReader { geometry in
                    let fitted = min(height, max(80, geometry.size.width / 1.4))
                    heroContent(height: fitted)
                        .frame(width: geometry.size.width, height: height)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("White chess pieces on a floating teal and white chessboard")
            .onAppear { updateAnimation() }
            .onChange(of: reduced) { _, _ in updateAnimation() }
    }

    private func heroContent(height: CGFloat) -> some View {
        ZStack {
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(chessHex: 0xA5FFF5).opacity(0.42), Color(chessHex: 0x4DE4DC).opacity(0.12), .clear],
                        center: .center,
                        startRadius: 5,
                        endRadius: height * 0.8
                    )
                )
                .frame(width: height * 1.6, height: height * 1.1)

            Circle()
                .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                .frame(width: height * 0.98, height: height * 0.98)

            Image("HomeHero")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(height: height - 12)
                .shadow(color: Color(chessHex: 0x012B33).opacity(0.38), radius: 16, x: 0, y: 16)
                .offset(y: floating && !reduced ? -4 : 3)

            Image(systemName: "sparkle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
                .offset(x: -height * 0.57, y: -height * 0.23)
            Image(systemName: "sparkle")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(chessHex: 0xD4FFF8).opacity(0.8))
                .offset(x: height * 0.61, y: -height * 0.1)
        }
        .frame(minWidth: 0, maxWidth: .infinity)
        .frame(height: height)
    }

    private func updateAnimation() {
        if reduced {
            withAnimation(nil) { floating = false }
        } else {
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                floating = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
