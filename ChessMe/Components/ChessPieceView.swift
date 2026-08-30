import SwiftUI

struct ChessPieceView: View {
    let type: ChessPieceType
    let color: ChessPieceColor
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            ChessPieceShape(type: type)
                .fill(fillColor)
                .shadow(
                    color: .black.opacity(color == .white ? 0.22 : 0.42),
                    radius: color == .white ? 1.15 : 1.35,
                    y: 0.9
                )

            ChessPieceShape(type: type)
                .stroke(strokeColor, lineWidth: color == .white ? 1.35 : (colorScheme == .dark ? 1.15 : 0.95))

            ChessPieceShape(type: type)
                .fill(
                    LinearGradient(
                        colors: highlightColors,
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .mask(ChessPieceShape(type: type))

            if type == .bishop {
                BishopDetailShape()
                    .stroke(strokeColor, lineWidth: 1.0)
            }

            if type == .knight {
                KnightDetailShape()
                    .stroke(strokeColor, lineWidth: 0.95)
            }
        }
        .aspectRatio(0.78, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var fillColor: Color {
        color == .white
            ? ChessTheme.whitePieceFill(for: colorScheme)
            : ChessTheme.blackPieceFill(for: colorScheme)
    }

    private var strokeColor: Color {
        color == .white
            ? ChessTheme.whitePieceStroke(for: colorScheme)
            : ChessTheme.blackPieceStroke(for: colorScheme)
    }

    private var highlightColors: [Color] {
        color == .white
            ? [Color.white.opacity(0.62), .clear]
            : [Color.white.opacity(colorScheme == .dark ? 0.18 : 0.13), .clear]
    }
}

#Preview("Pieces") {
    HStack(spacing: 8) {
        ForEach(ChessPieceType.allCases, id: \.self) { type in
            VStack {
                ChessPieceView(type: type, color: .white)
                ChessPieceView(type: type, color: .black)
            }
            .frame(width: 48, height: 110)
        }
    }
    .padding()
    .background(Color(red: 0.72, green: 0.74, blue: 0.76))
}
