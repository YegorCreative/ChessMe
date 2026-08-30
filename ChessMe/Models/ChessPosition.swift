import Foundation

nonisolated struct ChessPosition: Hashable, Codable, Sendable {
    let file: Int
    let rank: Int

    static let boardDimension = 8
    static let squareCount = boardDimension * boardDimension

    static var allBoardPositions: [ChessPosition] {
        (0..<boardDimension).flatMap { rank in
            (0..<boardDimension).map { file in
                ChessPosition(file: file, rank: rank)
            }
        }
    }

    var isWithinBoard: Bool {
        (0..<Self.boardDimension).contains(file) && (0..<Self.boardDimension).contains(rank)
    }

    var index: Int {
        rank * Self.boardDimension + file
    }

    var algebraic: String {
        fileLetter + rankLabel
    }

    var fileLetter: String {
        let scalar = UnicodeScalar(UInt8(ascii: "a") + UInt8(file))
        return String(Character(scalar))
    }

    var rankLabel: String {
        String(rank + 1)
    }

    init(file: Int, rank: Int) {
        self.file = file
        self.rank = rank
    }

    init?(index: Int) {
        guard (0..<Self.squareCount).contains(index) else {
            return nil
        }

        self.init(file: index % Self.boardDimension, rank: index / Self.boardDimension)
    }

    init?(algebraic: String) {
        let normalized = algebraic.lowercased()
        guard normalized.count == 2 else {
            return nil
        }

        let fileChar = normalized[normalized.startIndex]
        let rankChar = normalized[normalized.index(after: normalized.startIndex)]
        guard let fileAscii = fileChar.asciiValue,
              let rankDigit = rankChar.wholeNumberValue
        else {
            return nil
        }

        let file = Int(fileAscii - UInt8(ascii: "a"))
        let rank = rankDigit - 1
        guard (0..<Self.boardDimension).contains(file),
              (0..<Self.boardDimension).contains(rank)
        else {
            return nil
        }

        self.init(file: file, rank: rank)
    }

    func offsetBy(file fileDelta: Int, rank rankDelta: Int) -> ChessPosition? {
        let position = ChessPosition(file: file + fileDelta, rank: rank + rankDelta)
        return position.isWithinBoard ? position : nil
    }
}
