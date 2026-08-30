import Foundation

nonisolated struct MoveFlags: OptionSet, Hashable, Codable, Sendable {
    let rawValue: Int

    static let capture = MoveFlags(rawValue: 1 << 0)
    static let castleKingside = MoveFlags(rawValue: 1 << 1)
    static let castleQueenside = MoveFlags(rawValue: 1 << 2)
    static let enPassant = MoveFlags(rawValue: 1 << 3)
    static let promotion = MoveFlags(rawValue: 1 << 4)
    static let doublePawnPush = MoveFlags(rawValue: 1 << 5)

    var isCastling: Bool {
        contains(.castleKingside) || contains(.castleQueenside)
    }
}

nonisolated struct Move: Hashable, Codable, Sendable {
    let from: ChessPosition
    let to: ChessPosition
    let promotion: ChessPieceType?
    let flags: MoveFlags

    init(
        from: ChessPosition,
        to: ChessPosition,
        promotion: ChessPieceType? = nil,
        flags: MoveFlags = []
    ) {
        self.from = from
        self.to = to
        self.promotion = promotion

        var resolvedFlags = flags
        if promotion != nil {
            resolvedFlags.insert(.promotion)
        }
        if resolvedFlags.contains(.enPassant) {
            resolvedFlags.insert(.capture)
        }
        self.flags = resolvedFlags
    }

    var isCapture: Bool {
        flags.contains(.capture)
    }

    var isCastling: Bool {
        flags.isCastling
    }

    var isEnPassant: Bool {
        flags.contains(.enPassant)
    }

    var isPromotion: Bool {
        flags.contains(.promotion) || promotion != nil
    }

    var isDoublePawnPush: Bool {
        flags.contains(.doublePawnPush)
    }

    var uci: String {
        var text = from.algebraic + to.algebraic
        if let promotion {
            text += promotion.promotionLetter
        }
        return text
    }
}
