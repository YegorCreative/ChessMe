import SwiftUI

struct BoardSquareView: View {
    let square: BoardSquareDisplayModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.chessHighContrast) private var highContrast

    var body: some View {
        ZStack {
            Rectangle()
                .fill(square.isLightSquare
                    ? ChessTheme.lightSquare(for: colorScheme, highContrast: highContrast)
                    : ChessTheme.darkSquare(for: colorScheme, highContrast: highContrast))

            if square.isLastMove {
                Rectangle()
                    .fill(ChessTheme.lastMoveFill(isLightSquare: square.isLightSquare, scheme: colorScheme))
            }

            if square.isGuideHighlight {
                Rectangle()
                    .fill(ChessTheme.accent.opacity(square.isLightSquare ? 0.12 : 0.16))
            }

            if square.isCheckedKing {
                Rectangle()
                    .fill(ChessTheme.checkCrimson.opacity(0.34))
            }

            if square.isSelected {
                Rectangle()
                    .strokeBorder(ChessTheme.accent, lineWidth: 2.2)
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

    private var dotColor: Color {
        ChessTheme.accent.opacity(square.isLightSquare ? 0.72 : 0.88)
    }
}
