import SwiftUI

struct ChessPieceShape: Shape {
    let type: ChessPieceType

    func path(in rect: CGRect) -> Path {
        let transform = CGAffineTransform(scaleX: rect.width / 100, y: rect.height / 100)
        var path: Path
        switch type {
        case .pawn:
            path = Self.pawn
        case .knight:
            path = Self.knight
        case .bishop:
            path = Self.bishop
        case .rook:
            path = Self.rook
        case .queen:
            path = Self.queen
        case .king:
            path = Self.king
        }
        return path.applying(transform)
    }

    private static var pawn: Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: 36, y: 8, width: 28, height: 28))
        path.addRoundedRect(in: CGRect(x: 30, y: 34, width: 40, height: 10), cornerSize: CGSize(width: 4, height: 4))
        path.move(to: CGPoint(x: 38, y: 44))
        path.addQuadCurve(to: CGPoint(x: 26, y: 78), control: CGPoint(x: 28, y: 58))
        path.addLine(to: CGPoint(x: 74, y: 78))
        path.addQuadCurve(to: CGPoint(x: 62, y: 44), control: CGPoint(x: 72, y: 58))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 20, y: 76, width: 60, height: 10), cornerSize: CGSize(width: 4, height: 4))
        path.addRoundedRect(in: CGRect(x: 14, y: 84, width: 72, height: 10), cornerSize: CGSize(width: 5, height: 5))
        return path
    }

    private static var rook: Path {
        var path = Path()
        path.move(to: CGPoint(x: 22, y: 8))
        path.addLine(to: CGPoint(x: 34, y: 8))
        path.addLine(to: CGPoint(x: 34, y: 18))
        path.addLine(to: CGPoint(x: 42, y: 18))
        path.addLine(to: CGPoint(x: 42, y: 8))
        path.addLine(to: CGPoint(x: 58, y: 8))
        path.addLine(to: CGPoint(x: 58, y: 18))
        path.addLine(to: CGPoint(x: 66, y: 18))
        path.addLine(to: CGPoint(x: 66, y: 8))
        path.addLine(to: CGPoint(x: 78, y: 8))
        path.addLine(to: CGPoint(x: 78, y: 28))
        path.addLine(to: CGPoint(x: 70, y: 36))
        path.addLine(to: CGPoint(x: 70, y: 72))
        path.addLine(to: CGPoint(x: 80, y: 82))
        path.addLine(to: CGPoint(x: 80, y: 92))
        path.addLine(to: CGPoint(x: 20, y: 92))
        path.addLine(to: CGPoint(x: 20, y: 82))
        path.addLine(to: CGPoint(x: 30, y: 72))
        path.addLine(to: CGPoint(x: 30, y: 36))
        path.addLine(to: CGPoint(x: 22, y: 28))
        path.closeSubpath()
        return path
    }

    private static var bishop: Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: 45, y: 4, width: 10, height: 10))
        path.move(to: CGPoint(x: 50, y: 14))
        path.addQuadCurve(to: CGPoint(x: 28, y: 48), control: CGPoint(x: 22, y: 24))
        path.addQuadCurve(to: CGPoint(x: 38, y: 62), control: CGPoint(x: 30, y: 58))
        path.addLine(to: CGPoint(x: 62, y: 62))
        path.addQuadCurve(to: CGPoint(x: 72, y: 48), control: CGPoint(x: 70, y: 58))
        path.addQuadCurve(to: CGPoint(x: 50, y: 14), control: CGPoint(x: 78, y: 24))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 32, y: 60, width: 36, height: 9), cornerSize: CGSize(width: 3, height: 3))
        path.move(to: CGPoint(x: 40, y: 69))
        path.addQuadCurve(to: CGPoint(x: 28, y: 80), control: CGPoint(x: 32, y: 74))
        path.addLine(to: CGPoint(x: 72, y: 80))
        path.addQuadCurve(to: CGPoint(x: 60, y: 69), control: CGPoint(x: 68, y: 74))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 22, y: 78, width: 56, height: 8), cornerSize: CGSize(width: 3, height: 3))
        path.addRoundedRect(in: CGRect(x: 16, y: 85, width: 68, height: 9), cornerSize: CGSize(width: 4, height: 4))
        return path
    }

    private static var queen: Path {
        var path = Path()
        path.move(to: CGPoint(x: 18, y: 22))
        path.addLine(to: CGPoint(x: 32, y: 52))
        path.addLine(to: CGPoint(x: 28, y: 16))
        path.addLine(to: CGPoint(x: 42, y: 48))
        path.addLine(to: CGPoint(x: 50, y: 8))
        path.addLine(to: CGPoint(x: 58, y: 48))
        path.addLine(to: CGPoint(x: 72, y: 16))
        path.addLine(to: CGPoint(x: 68, y: 52))
        path.addLine(to: CGPoint(x: 82, y: 22))
        path.addLine(to: CGPoint(x: 70, y: 62))
        path.addLine(to: CGPoint(x: 30, y: 62))
        path.closeSubpath()
        path.addEllipse(in: CGRect(x: 13, y: 14, width: 10, height: 10))
        path.addEllipse(in: CGRect(x: 23, y: 8, width: 10, height: 10))
        path.addEllipse(in: CGRect(x: 45, y: 2, width: 10, height: 10))
        path.addEllipse(in: CGRect(x: 67, y: 8, width: 10, height: 10))
        path.addEllipse(in: CGRect(x: 77, y: 14, width: 10, height: 10))
        path.addRoundedRect(in: CGRect(x: 30, y: 60, width: 40, height: 9), cornerSize: CGSize(width: 3, height: 3))
        path.move(to: CGPoint(x: 38, y: 69))
        path.addQuadCurve(to: CGPoint(x: 26, y: 80), control: CGPoint(x: 28, y: 74))
        path.addLine(to: CGPoint(x: 74, y: 80))
        path.addQuadCurve(to: CGPoint(x: 62, y: 69), control: CGPoint(x: 72, y: 74))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 20, y: 78, width: 60, height: 8), cornerSize: CGSize(width: 3, height: 3))
        path.addRoundedRect(in: CGRect(x: 14, y: 85, width: 72, height: 9), cornerSize: CGSize(width: 4, height: 4))
        return path
    }

    private static var king: Path {
        var path = Path()
        path.addRoundedRect(in: CGRect(x: 46, y: 2, width: 8, height: 22), cornerSize: CGSize(width: 2, height: 2))
        path.addRoundedRect(in: CGRect(x: 38, y: 8, width: 24, height: 8), cornerSize: CGSize(width: 2, height: 2))
        path.move(to: CGPoint(x: 28, y: 28))
        path.addQuadCurve(to: CGPoint(x: 50, y: 22), control: CGPoint(x: 32, y: 22))
        path.addQuadCurve(to: CGPoint(x: 72, y: 28), control: CGPoint(x: 68, y: 22))
        path.addLine(to: CGPoint(x: 66, y: 52))
        path.addQuadCurve(to: CGPoint(x: 50, y: 58), control: CGPoint(x: 64, y: 56))
        path.addQuadCurve(to: CGPoint(x: 34, y: 52), control: CGPoint(x: 36, y: 56))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 30, y: 54, width: 40, height: 9), cornerSize: CGSize(width: 3, height: 3))
        path.move(to: CGPoint(x: 38, y: 63))
        path.addQuadCurve(to: CGPoint(x: 28, y: 80), control: CGPoint(x: 30, y: 72))
        path.addLine(to: CGPoint(x: 72, y: 80))
        path.addQuadCurve(to: CGPoint(x: 62, y: 63), control: CGPoint(x: 70, y: 72))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 22, y: 78, width: 56, height: 8), cornerSize: CGSize(width: 3, height: 3))
        path.addRoundedRect(in: CGRect(x: 14, y: 85, width: 72, height: 9), cornerSize: CGSize(width: 4, height: 4))
        return path
    }

    private static var knight: Path {
        var path = Path()
        path.move(to: CGPoint(x: 74, y: 92))
        path.addLine(to: CGPoint(x: 22, y: 92))
        path.addLine(to: CGPoint(x: 22, y: 84))
        path.addLine(to: CGPoint(x: 32, y: 78))
        path.addLine(to: CGPoint(x: 34, y: 62))
        path.addCurve(
            to: CGPoint(x: 28, y: 38),
            control1: CGPoint(x: 22, y: 56),
            control2: CGPoint(x: 18, y: 46)
        )
        path.addCurve(
            to: CGPoint(x: 22, y: 22),
            control1: CGPoint(x: 20, y: 34),
            control2: CGPoint(x: 16, y: 28)
        )
        path.addCurve(
            to: CGPoint(x: 36, y: 10),
            control1: CGPoint(x: 24, y: 12),
            control2: CGPoint(x: 30, y: 8)
        )
        path.addCurve(
            to: CGPoint(x: 58, y: 14),
            control1: CGPoint(x: 44, y: 6),
            control2: CGPoint(x: 52, y: 8)
        )
        path.addCurve(
            to: CGPoint(x: 72, y: 32),
            control1: CGPoint(x: 68, y: 16),
            control2: CGPoint(x: 74, y: 24)
        )
        path.addCurve(
            to: CGPoint(x: 68, y: 52),
            control1: CGPoint(x: 76, y: 40),
            control2: CGPoint(x: 72, y: 48)
        )
        path.addLine(to: CGPoint(x: 70, y: 78))
        path.addLine(to: CGPoint(x: 78, y: 84))
        path.addLine(to: CGPoint(x: 78, y: 92))
        path.closeSubpath()
        return path
    }
}

struct BishopDetailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let transform = CGAffineTransform(scaleX: rect.width / 100, y: rect.height / 100)
        var path = Path()
        path.move(to: CGPoint(x: 50, y: 22))
        path.addLine(to: CGPoint(x: 50, y: 48))
        path.move(to: CGPoint(x: 44, y: 34))
        path.addLine(to: CGPoint(x: 56, y: 38))
        return path.applying(transform)
    }
}

struct KnightDetailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let transform = CGAffineTransform(scaleX: rect.width / 100, y: rect.height / 100)
        var path = Path()
        path.addEllipse(in: CGRect(x: 44, y: 18, width: 7, height: 7))
        path.move(to: CGPoint(x: 30, y: 28))
        path.addQuadCurve(to: CGPoint(x: 22, y: 36), control: CGPoint(x: 24, y: 30))
        return path.applying(transform)
    }
}
