import SwiftUI

struct AppearanceSettingsView: View {
    @EnvironmentObject private var preferences: AppPreferences
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Appearance")
                            .font(.largeTitle.weight(.semibold))
                            .chessPrimaryText()
                        Text("Text, comfort, and the pieces on the board.")
                            .font(.title3)
                            .chessSupportingText()
                        Text("Academy progress and these settings sync with iCloud when this Apple ID is signed in.")
                            .font(.subheadline)
                            .chessSupportingText()
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Text size")

                        Picker("Text size", selection: $preferences.textSize) {
                            ForEach(ChessTextSize.allCases) { size in
                                Text(size.title).tag(size)
                            }
                        }
                        .pickerStyle(.segmented)
                        .accessibilityLabel("Text size")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Accessibility")

                        toggle("Bold text", isOn: $preferences.boldText)
                        toggle("High contrast board", isOn: $preferences.highContrastBoard)
                        toggle("Board coordinates", isOn: $preferences.showCoordinates)
                        toggle("Haptics", isOn: $preferences.hapticsEnabled)
                        toggle("Reduce motion", isOn: $preferences.reduceMotion)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Piece set")

                        ForEach(PieceTheme.allCases) { theme in
                            Button {
                                preferences.pieceTheme = theme
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(theme.title)
                                                .font(.headline)
                                                .chessPrimaryText()
                                            Text(theme.summary)
                                                .font(.subheadline)
                                                .chessSupportingText()
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        Spacer(minLength: 8)
                                        if preferences.pieceTheme == theme {
                                            Image(systemName: "checkmark")
                                                .font(.body.weight(.semibold))
                                                .foregroundStyle(ChessTheme.accent)
                                        }
                                    }

                                    HStack(spacing: 2) {
                                        ForEach(ChessPieceType.allCases, id: \.self) { type in
                                            ChessPieceView(type: type, color: .white)
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 50)
                                                .padding(.vertical, 7)
                                        }
                                    }
                                    .padding(.horizontal, 6)
                                    .background {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(ChessTheme.darkSquare(for: colorScheme))
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .strokeBorder(ChessTheme.frameFill(for: colorScheme).opacity(0.45), lineWidth: 1)
                                    }
                                    .environment(\.pieceTheme, theme)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .chessGlassInteractive(cornerRadius: 18)
                                .chessSelectionStroke(isSelected: preferences.pieceTheme == theme, cornerRadius: 18)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(preferences.pieceTheme == theme ? .isSelected : [])
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.headline)
                .chessPrimaryText()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .chessGlassInteractive(cornerRadius: 18)
    }
}
