import SwiftUI

struct ComputerPlayView: View {
    @State private var strength: ComputerStrength = .casual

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
                            .foregroundStyle(.secondary)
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
                                            .foregroundStyle(.secondary)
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
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(strength == option ? .isSelected : [])
                        }
                    }

                    Text(ComputerPlayAvailability.shortReason)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)

                    Text(ComputerPlayAvailability.reason)
                        .font(.footnote)
                        .foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)

                    Button("Play") {}
                        .buttonStyle(.glass)
                        .controlSize(.large)
                        .disabled(true)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel("Play is unavailable until Stockfish is integrated")
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
