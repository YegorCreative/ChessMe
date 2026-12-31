import SwiftUI

struct HomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.chessTextSize) private var textSize

    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header

                    VStack(alignment: .leading, spacing: 12) {
                        HomeSectionLabel(title: "Play")

                        NavigationLink(destination: ComputerPlayView()) {
                            HomeEntryCard(
                                title: "vs Computer",
                                subtitle: "A full game against ChessMe.",
                                systemImage: "cpu"
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: TwoPlayerSetupView()) {
                            HomeEntryCard(
                                title: "Two Player",
                                subtitle: "Pass the phone, or sit across the table.",
                                systemImage: "person.2"
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HomeSectionLabel(title: "Learn")

                        NavigationLink(destination: AcademyPathwayView()) {
                            HomeEntryCard(
                                title: "ChessAcademy",
                                subtitle: "The pieces, then how a game starts.",
                                systemImage: "text.book.closed"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, horizontalSizeClass == .regular ? 80 : 48)
                .padding(.bottom, 40)
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AppearanceSettingsView()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                .accessibilityLabel("Appearance and accessibility")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ChessMe")
                .font(.system(size: (horizontalSizeClass == .regular ? 52 : 44) * textSize.titleScale, weight: .semibold, design: .serif))
                .foregroundStyle(.primary)

            Text("Play. Learn. Improve.")
                .font(.title3)
                .chessSupportingText()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var maxContentWidth: CGFloat {
        horizontalSizeClass == .regular ? 560 : 560
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
