import SwiftUI

struct ChessPieceView: View {
    let type: ChessPieceType
    let color: ChessPieceColor
    @Environment(\.pieceTheme) private var pieceTheme

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            guard side > 0 else { return }
            let origin = CGPoint(x: (size.width - side) / 2, y: (size.height - side) / 2)
            let scale = side / 45
            let transform = CGAffineTransform(scaleX: scale, y: scale)
                .concatenating(CGAffineTransform(translationX: origin.x, y: origin.y))
            let palette = PiecePalette.make(theme: pieceTheme, color: color)
            for mark in PieceArtwork.marks(theme: pieceTheme, type: type, color: color) {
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
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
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
            .background(ChessTheme.darkSquare(for: .light))
            .environment(\.pieceTheme, theme)
        }
    }
    .padding()
}
