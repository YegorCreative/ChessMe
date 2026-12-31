import SwiftUI

struct ChessPieceView: View {
    let type: ChessPieceType
    let color: ChessPieceColor
    @Environment(\.pieceTheme) private var pieceTheme

    var body: some View {
        Group {
            if let assetName = pieceTheme.assetName(for: type, color: color) {
                Image(assetName)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(1, contentMode: .fit)
                    .shadow(color: subtleEdge, radius: 0.7, x: 0, y: 0)
                    .shadow(color: .black.opacity(0.32), radius: 2.2, x: 0, y: 1.8)
            } else {
                classicVectorView
                    .shadow(color: .black.opacity(0.24), radius: 1.6, x: 0, y: 1.2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var subtleEdge: Color {
        switch pieceTheme {
        case .ceramic, .sculptural, .filigree, .lowPoly, .toyFriends:
            return color == .black ? Color.white.opacity(0.42) : Color.black.opacity(0.48)
        case .classic:
            return .clear
        }
    }

    private var classicVectorView: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            guard side > 0 else { return }
            // Zoom slightly from the 45x45 Staunton artboard so Classic fills ~88-90% of the square
            let artboard: CGFloat = 38.0
            let scale = side / artboard
            let offset = (45.0 - artboard) / 2.0
            let origin = CGPoint(
                x: (size.width - side) / 2 - offset * scale,
                y: (size.height - side) / 2 - (offset + 0.5) * scale
            )
            let transform = CGAffineTransform(scaleX: scale, y: scale)
                .concatenating(CGAffineTransform(translationX: origin.x, y: origin.y))
            let palette = PiecePalette.make(theme: .classic, color: color)
            for mark in PieceArtwork.marks(theme: .classic, type: type, color: color) {
                let path = mark.path.applying(transform)
                if let tone = mark.fill {
                    let style = FillStyle(eoFill: mark.evenOdd)
                    if tone == .body {
                        let bounds = path.boundingRect
                        context.fill(
                            path,
                            with: .linearGradient(
                                Gradient(colors: [palette.highlight, palette.body, palette.shade]),
                                startPoint: CGPoint(x: bounds.midX, y: bounds.minY),
                                endPoint: CGPoint(x: bounds.midX, y: bounds.maxY)
                            ),
                            style: style
                        )
                    } else {
                        context.fill(path, with: .color(palette.color(for: tone)), style: style)
                    }
                }
                if let tone = mark.stroke, mark.lineWidth > 0 {
                    context.stroke(
                        path,
                        with: .color(palette.color(for: tone)),
                        style: StrokeStyle(lineWidth: mark.lineWidth * scale, lineCap: mark.cap, lineJoin: mark.join)
                    )
                }
            }
        }
    }
}

#Preview("Pieces") {
    VStack(spacing: 12) {
        ForEach(PieceTheme.allCases) { theme in
            HStack(spacing: 4) {
                ForEach(ChessPieceType.allCases, id: \.self) { type in
                    ChessPieceView(type: type, color: .white)
                        .frame(width: 44, height: 44)
                }
            }
            .padding(8)
            .background(ChessTheme.darkSquare(for: .light, boardTheme: theme.defaultBoardTheme))
            .environment(\.pieceTheme, theme)
        }
    }
    .padding()
}
