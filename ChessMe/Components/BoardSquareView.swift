import SwiftUI

struct BoardSquareView: View {
    let square: BoardSquareDisplayModel
    @Environment(\.colorScheme) private var environmentScheme
    @Environment(\.chessSystemScheme) private var systemScheme
    private var colorScheme: ColorScheme { systemScheme ?? environmentScheme }
    @Environment(\.boardTheme) private var boardTheme
    @Environment(\.chessHighContrast) private var highContrast

    var body: some View {
        ZStack {
            Rectangle()
                .fill(square.isLightSquare
                    ? ChessTheme.lightSquare(for: colorScheme, boardTheme: boardTheme, highContrast: highContrast)
                    : ChessTheme.darkSquare(for: colorScheme, boardTheme: boardTheme, highContrast: highContrast))

            if !highContrast {
                boardSurfaceAccent
            }

            if square.isLastMove {
                Rectangle()
                    .fill(ChessTheme.lastMoveFill(isLightSquare: square.isLightSquare, scheme: colorScheme))
            }

            if square.isGuideHighlight {
                Rectangle()
                    .fill(ChessTheme.boardAccent.opacity(square.isLightSquare ? 0.12 : 0.16))
            }

            if square.isCheckedKing {
                Rectangle()
                    .fill(ChessTheme.checkCrimson.opacity(0.34))
            }

            if square.isSelected {
                Rectangle()
                    .strokeBorder(ChessTheme.boardAccent, lineWidth: 2.2)
                    .padding(1.5)
                    .allowsHitTesting(false)
            }

            if square.isLegalDestination {
                Circle()
                    .fill(dotColor)
                    .frame(width: 13, height: 13)
                    .allowsHitTesting(false)
            }

            if square.isCaptureDestination {
                Circle()
                    .strokeBorder(dotColor, lineWidth: 2.6)
                    .padding(5)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(square.accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var boardSurfaceAccent: some View {
        switch boardTheme {
        case .ceramic:
            Rectangle()
                .strokeBorder(Color.white.opacity(square.isLightSquare ? 0.35 : 0.08), lineWidth: 0.5)
                .allowsHitTesting(false)
        case .sculptural:
            LinearGradient(
                colors: [Color.white.opacity(0.08), .clear, Color.black.opacity(0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .allowsHitTesting(false)
        case .filigree:
            LinearGradient(
                colors: [
                    Color.white.opacity(square.isLightSquare ? 0.14 : 0.06),
                    .clear,
                    Color(red: 0.36, green: 0.28, blue: 0.20).opacity(square.isLightSquare ? 0.05 : 0.10),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .allowsHitTesting(false)
        case .lowPoly:
            LinearGradient(
                colors: [Color.white.opacity(0.04), Color.black.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .allowsHitTesting(false)
        case .classic, .toyFriends:
            EmptyView()
        }
    }

    private var dotColor: Color {
        ChessTheme.boardAccent.opacity(square.isLightSquare ? 0.72 : 0.88)
    }
}
