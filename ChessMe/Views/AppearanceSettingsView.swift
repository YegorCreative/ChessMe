import SwiftUI

struct AppearanceSettingsView: View {
    @EnvironmentObject private var preferences: AppPreferences
    @Environment(\.colorScheme) private var environmentScheme
    @Environment(\.chessSystemScheme) private var systemScheme
    private var colorScheme: ColorScheme { systemScheme ?? environmentScheme }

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

                                    piecePreviewStrip(for: theme)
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

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Board theme")

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                            ForEach(BoardTheme.allCases) { board in
                                Button {
                                    preferences.boardTheme = board
                                } label: {
                                    HStack(spacing: 10) {
                                        boardSwatch(for: board)
                                        Text(board.title)
                                            .font(.subheadline.weight(.semibold))
                                            .chessPrimaryText()
                                            .multilineTextAlignment(.leading)
                                            .lineLimit(2)
                                        Spacer(minLength: 2)
                                        if preferences.boardTheme == board {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(ChessTheme.accent)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .chessGlassInteractive(cornerRadius: 14)
                                    .chessSelectionStroke(isSelected: preferences.boardTheme == board, cornerRadius: 14)
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(preferences.boardTheme == board ? .isSelected : [])
                            }
                        }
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
                        HomeSectionLabel(title: "About")

                        NavigationLink(destination: CreditsView()) {
                            HStack {
                                Text("Credits & Acknowledgements")
                                    .font(.headline)
                                    .chessPrimaryText()
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .chessSupportingText()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .chessGlassInteractive(cornerRadius: 18)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
    }

    private func piecePreviewStrip(for theme: PieceTheme) -> some View {
        let board = theme.defaultBoardTheme
        let types: [ChessPieceType] = [.king, .queen, .rook, .bishop, .knight, .pawn]
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(types.enumerated()), id: \.offset) { idx, type in
                    let isLight = idx.isMultiple(of: 2)
                    ZStack {
                        Rectangle()
                            .fill(isLight
                                ? ChessTheme.lightSquare(for: colorScheme, boardTheme: board)
                                : ChessTheme.darkSquare(for: colorScheme, boardTheme: board))
                        ChessPieceView(type: type, color: .white)
                            .padding(3)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                }
            }
            HStack(spacing: 0) {
                ForEach(Array(types.enumerated()), id: \.offset) { idx, type in
                    let isLight = !idx.isMultiple(of: 2)
                    ZStack {
                        Rectangle()
                            .fill(isLight
                                ? ChessTheme.lightSquare(for: colorScheme, boardTheme: board)
                                : ChessTheme.darkSquare(for: colorScheme, boardTheme: board))
                        ChessPieceView(type: type, color: .black)
                            .padding(3)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(4)
        .background {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(ChessTheme.frameFill(for: colorScheme, boardTheme: board))
        }
        .environment(\.pieceTheme, theme)
        .environment(\.boardTheme, board)
    }

    private func boardSwatch(for board: BoardTheme) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ChessTheme.lightSquare(for: colorScheme, boardTheme: board)
                ChessTheme.darkSquare(for: colorScheme, boardTheme: board)
            }
            HStack(spacing: 0) {
                ChessTheme.darkSquare(for: colorScheme, boardTheme: board)
                ChessTheme.lightSquare(for: colorScheme, boardTheme: board)
            }
        }
        .frame(width: 26, height: 26)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .padding(3)
        .background {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(ChessTheme.frameFill(for: colorScheme, boardTheme: board))
        }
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
