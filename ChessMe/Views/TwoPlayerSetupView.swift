import SwiftUI

struct TwoPlayerSetupView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var mode: PlayMode = .passAndPlay
    @State private var orientation: BoardOrientationPreference = .flipEachTurn
    @State private var timeControl: TimeControl?

    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Two Player")
                            .font(.largeTitle.weight(.semibold))
                        Text("One board. Two people.")
                            .font(.title3)
                            .chessSupportingText()
                    }
                    .padding(.bottom, 4)

                    if prefersTableFirst {
                        tableCard
                        passCard
                    } else {
                        passCard
                        tableCard
                    }

                    if mode == .passAndPlay {
                        VStack(alignment: .leading, spacing: 10) {
                            HomeSectionLabel(title: "When you pass the phone")

                            ForEach(BoardOrientationPreference.allCases) { option in
                                Button {
                                    orientation = option
                                    mode = .passAndPlay
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(option.title)
                                                .font(.headline)
                                                .foregroundStyle(.primary)
                                            Text(option.summary)
                                                .font(.subheadline)
                                                .chessSupportingText()
                                        }
                                        Spacer()
                                        if orientation == option {
                                            Image(systemName: "checkmark")
                                                .font(.body.weight(.semibold))
                                                .foregroundStyle(ChessTheme.accent)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .chessGlassInteractive(cornerRadius: 18)
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(orientation == option ? .isSelected : [])
                            }
                        }
                    }

                    TimeControlPicker(selection: $timeControl)

                NewGameLink(configuration: selectedConfiguration) {
                        Text(mode == .table ? "Sit down to play" : "Start Pass & Play")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.large)
                    .padding(.top, 8)
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
        .onAppear {
            if prefersTableFirst {
                mode = .table
            }
        }
    }

    private var passCard: some View {
        Button {
            mode = .passAndPlay
        } label: {
            HomeEntryCard(
                title: "Pass & Play",
                subtitle: "Best for iPhone.",
                systemImage: "iphone",
                footnote: mode == .passAndPlay ? "Selected" : nil,
                showsChevron: false
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(mode == .passAndPlay ? .isSelected : [])
    }

    private var tableCard: some View {
        Button {
            mode = .table
        } label: {
            HomeEntryCard(
                title: "Table Mode",
                subtitle: "Designed especially for iPad.",
                systemImage: "ipad",
                footnote: mode == .table ? "Selected" : nil,
                showsChevron: false
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(mode == .table ? .isSelected : [])
    }

    private var prefersTableFirst: Bool {
        horizontalSizeClass == .regular
    }

    private var selectedConfiguration: PlayConfiguration {
        var configuration: PlayConfiguration
        switch mode {
        case .table:
            configuration = .table
        case .passAndPlay:
            configuration = .passAndPlay
            configuration.orientation = orientation
        case .vsComputer:
            configuration = .passAndPlay
        }
        configuration.timeControl = timeControl
        return configuration
    }
}
