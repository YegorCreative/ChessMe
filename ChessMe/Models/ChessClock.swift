import Foundation

nonisolated struct TimeControl: Codable, Equatable, Hashable, Sendable {
    let initialSeconds: Double
    let incrementSeconds: Double

    init(minutes: Double, increment: Double = 0) {
        initialSeconds = min(max(minutes, 0.1), 180) * 60
        incrementSeconds = min(max(increment, 0), 180)
    }

    static let presets: [TimeControl] = [
        TimeControl(minutes: 1),
        TimeControl(minutes: 3, increment: 2),
        TimeControl(minutes: 5),
        TimeControl(minutes: 10),
        TimeControl(minutes: 15, increment: 10)
    ]

    var isValid: Bool {
        initialSeconds.isFinite && incrementSeconds.isFinite
            && initialSeconds > 0 && initialSeconds <= 180 * 60
            && incrementSeconds >= 0 && incrementSeconds <= 180
    }

    var title: String {
        func number(_ value: Double) -> String {
            value.rounded() == value ? String(Int(value)) : String(format: "%.1f", value)
        }
        return "\(number(initialSeconds / 60))+\(number(incrementSeconds))"
    }

    var category: String {
        let estimate = initialSeconds + 40 * incrementSeconds
        if estimate < 180 { return "Bullet" }
        if estimate < 600 { return "Blitz" }
        return "Rapid"
    }
}

nonisolated struct ChessClock: Codable, Equatable, Sendable {
    let control: TimeControl
    private(set) var white: Double
    private(set) var black: Double
    private(set) var active: ChessPieceColor

    init(control: TimeControl, active: ChessPieceColor = .white) {
        self.control = control
        white = control.initialSeconds
        black = control.initialSeconds
        self.active = active
    }

    var isValid: Bool {
        control.isValid && white.isFinite && black.isFinite && white >= 0 && black >= 0
    }

    func remaining(for color: ChessPieceColor) -> Double {
        color == .white ? white : black
    }

    var flagged: ChessPieceColor? {
        remaining(for: active) <= 0 ? active : nil
    }

    mutating func advance(by seconds: Double) {
        guard seconds.isFinite, seconds > 0 else { return }
        let value = max(0, remaining(for: active) - seconds)
        if active == .white { white = value } else { black = value }
    }

    mutating func completeMove(next: ChessPieceColor, addIncrement: Bool = true) {
        guard flagged == nil else { return }
        if addIncrement {
            if active == .white {
                white += control.incrementSeconds
            } else {
                black += control.incrementSeconds
            }
        }
        active = next
    }

    mutating func setActive(_ color: ChessPieceColor) {
        active = color
    }

    static func format(_ seconds: Double) -> String {
        let value = max(0, seconds)
        if value <= 10 {
            let tenths = Int(ceil(value * 10 - 0.0000001))
            let safe = max(0, tenths)
            return "\(safe / 10).\(safe % 10)"
        }
        let total = Int(ceil(value))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secs = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }
}

nonisolated extension ChessEngine {
    func hasInsufficientMatingMaterial(_ color: ChessPieceColor, in state: GameState) -> Bool {
        var minors: [ChessPieceType] = []
        var bishopColors = Set<Int>()
        var majorOrPawn = false
        state.board.forEachPiece { position, piece in
            guard piece.color == color, piece.type != .king else { return }
            switch piece.type {
            case .pawn, .rook, .queen:
                majorOrPawn = true
            case .knight:
                minors.append(.knight)
            case .bishop:
                minors.append(.bishop)
                bishopColors.insert((position.file + position.rank) % 2)
            case .king:
                break
            }
        }
        if majorOrPawn { return false }
        if minors.count <= 1 { return true }
        return !minors.contains(.knight) && bishopColors.count == 1
    }
}
