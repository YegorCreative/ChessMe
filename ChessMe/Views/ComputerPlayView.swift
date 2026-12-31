import SwiftUI

struct ComputerPlayView: View {
    @State private var strength: ComputerStrength = .casual
    @State private var humanColor: ChessPieceColor = .white
    @State private var timeControl: TimeControl?

    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("vs Computer")
                            .font(.largeTitle.weight(.semibold))
                        Text("Play against ChessMe.")
                            .font(.title3)
                            .chessSupportingText()
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "You play")

                        HStack(spacing: 10) {
                            colorButton(.white, title: "White")
                            colorButton(.black, title: "Black")
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Strength")

                        ForEach(ComputerStrength.allCases) { option in
                            Button {
                                strength = option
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
                                    if strength == option {
                                        Image(systemName: "checkmark")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(ChessTheme.accent)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .chessGlassInteractive(cornerRadius: 18)
                                .chessSelectionStroke(isSelected: strength == option, cornerRadius: 18)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(strength == option ? .isSelected : [])
                        }
                    }

                    TimeControlPicker(selection: $timeControl)

                    NewGameLink(configuration: selectedConfiguration) {
                        Text("Play")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.large)
                    .accessibilityLabel("Play \(humanColor == .white ? "White" : "Black") against \(strength.title)")

                    Text(ComputerPlayAvailability.reason)
                        .font(.footnote)
                        .chessSupportingText()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
    }

    private var selectedConfiguration: PlayConfiguration {
        var configuration = PlayConfiguration.vsComputer(humanColor: humanColor, strength: strength)
        configuration.timeControl = timeControl
        return configuration
    }

    private func colorButton(_ color: ChessPieceColor, title: String) -> some View {
        Button {
            humanColor = color
        } label: {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                if humanColor == color {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(ChessTheme.accent)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .chessGlassInteractive(cornerRadius: 18)
            .chessSelectionStroke(isSelected: humanColor == color, cornerRadius: 18)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(humanColor == color ? .isSelected : [])
    }
}
