import SwiftUI
import Testing
import UIKit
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

    @Test func classicDrawsAllSixPieces() {
        for type in ChessPieceType.allCases {
            for color in ChessPieceColor.allCases {
                let marks = PieceArtwork.marks(theme: .classic, type: type, color: color)
                #expect(!marks.isEmpty)
                let bounds = marks.reduce(CGRect.null) { $0.union($1.path.boundingRect) }
                #expect(bounds.width > 8)
                #expect(bounds.height > 16)
            }
        }
    }

    @Test func everyImageSetLoadsAllTwelveAssets() {
        let imageThemes = PieceTheme.allCases.filter { $0 != .classic }
        #expect(imageThemes.count == 5)
        for theme in imageThemes {
            for type in ChessPieceType.allCases {
                for color in ChessPieceColor.allCases {
                    let name = theme.assetName(for: type, color: color)
                    #expect(name != nil)
                    if let name {
                        #expect(UIImage(named: name) != nil, "Missing asset \(name)")
                    }
                }
            }
        }
    }

    @Test func legacyThemeNamesMigrateToClassic() {
        for legacy in ["royal", "adventure", "heroes", "world", "unknown", ""] {
            #expect(PieceTheme.migrated(from: legacy) == .classic)
        }
        #expect(PieceTheme.migrated(from: "ceramic") == .ceramic)
        #expect(PieceTheme.migrated(from: "toyFriends") == .toyFriends)
    }
}
