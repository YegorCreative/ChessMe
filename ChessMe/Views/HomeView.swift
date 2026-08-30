import SwiftUI

struct HomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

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
                                subtitle: "Play against ChessMe."
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: TwoPlayerSetupView()) {
                            HomeEntryCard(
                                title: "Two Player",
                                subtitle: "Play together on this device."
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HomeSectionLabel(title: "Learn")

                        NavigationLink(destination: AcademyPathwayView()) {
                            HomeEntryCard(
                                title: "ChessAcademy",
                                subtitle: "Learn chess one idea at a time."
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
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("ChessMe")
                .font(.system(size: horizontalSizeClass == .regular ? 52 : 44, weight: .semibold, design: .serif))
                .foregroundStyle(.primary)

            Text("Play. Learn. Improve.")
                .font(.title3)
                .foregroundStyle(.secondary)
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
