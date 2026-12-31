import SwiftUI
import Testing
@testable import ChessMe

@MainActor
struct PieceArtworkTests {
    @Test func classicKnightReachesPastTheNeck() {
        let marks = PieceArtwork.marks(theme: .classic, type: .knight, color: .white)
        let bounds = marks.reduce(CGRect.null) { partial, mark in
            partial.union(mark.path.boundingRect)
        }
        #expect(bounds.minX < 10)
        #expect(bounds.maxX > 34)
        #expect(bounds.height > 28)
    }

    @Test func everySetDrawsAllSixPieces() {
        for theme in PieceTheme.allCases {
            for type in ChessPieceType.allCases {
                for color in ChessPieceColor.allCases {
                    let marks = PieceArtwork.marks(theme: theme, type: type, color: color)
                    #expect(!marks.isEmpty)
                    let bounds = marks.reduce(CGRect.null) { $0.union($1.path.boundingRect) }
                    #expect(bounds.width > 8)
                    #expect(bounds.height > 16)
                }
            }
        }
    }
}
