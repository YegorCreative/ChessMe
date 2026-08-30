import Testing
@testable import ChessMe

struct SpecialMovesTests {
    private let engine = ChessEngine()

    @Test func castlingIsForbiddenThroughCheck() {
        let state = TestPosition.state(
            [
                "e1": "K",
                "h1": "R",
                "f8": "r",
                "e8": "k",
            ],
            castlingRights: .white
        )
        let moves = engine.legalMoves(from: TestPosition.square("e1"), in: state)

        #expect(!moves.containsMove(from: "e1", to: "g1"))
        #expect(!moves.contains { $0.flags.contains(.castleKingside) })
    }

    @Test func castlingRightsAreLostAfterKingMove() {
        let state = TestPosition.state(
            [
                "e1": "K",
                "a1": "R",
                "h1": "R",
                "e8": "k",
            ],
            castlingRights: .white
        )
        let kingMove = engine.move(
            from: TestPosition.square("e1"),
            to: TestPosition.square("e2"),
            on: state
        )!
        let next = engine.apply(kingMove, to: state)

        #expect(!next.castlingRights.contains(.whiteKingside))
        #expect(!next.castlingRights.contains(.whiteQueenside))

        let whiteToMove = GameState(
            board: next.board,
            sideToMove: .white,
            castlingRights: next.castlingRights
        )
        guard let returnMove = engine.move(
            from: TestPosition.square("e2"),
            to: TestPosition.square("e1"),
            on: whiteToMove
        ) else {
            Issue.record("King could not return from e2 to e1")
            return
        }
        let returned = engine.apply(returnMove, to: whiteToMove)
        let destinations = engine.legalMoves(from: TestPosition.square("e1"), in: returned)
            .map(\.to.algebraic)

        #expect(!destinations.contains("g1"))
        #expect(!destinations.contains("c1"))
        #expect(!returned.castlingRights.contains(.whiteKingside))
        #expect(!returned.castlingRights.contains(.whiteQueenside))
    }

    @Test func castlingRightsAreLostAfterRookMove() {
        let state = TestPosition.state(
            [
                "e1": "K",
                "a1": "R",
                "h1": "R",
                "e8": "k",
            ],
            castlingRights: .white
        )
        let rookMove = engine.move(
            from: TestPosition.square("h1"),
            to: TestPosition.square("h2"),
            on: state
        )!
        let next = engine.apply(rookMove, to: state)

        #expect(!next.castlingRights.contains(.whiteKingside))
        #expect(next.castlingRights.contains(.whiteQueenside))
    }

    @Test func castlingRightsAreLostAfterRookCapture() {
        let state = TestPosition.state(
            [
                "e1": "K",
                "a1": "R",
                "h1": "R",
                "a8": "q",
                "e8": "k",
            ],
            sideToMove: .black,
            castlingRights: .all
        )
        let capture = engine.move(
            from: TestPosition.square("a8"),
            to: TestPosition.square("a1"),
            on: state
        )!
        let next = engine.apply(capture, to: state)

        #expect(!next.castlingRights.contains(.whiteQueenside))
        #expect(next.castlingRights.contains(.whiteKingside))
    }

    @Test func enPassantCapture() {
        let state = TestPosition.state(
            [
                "e5": "P",
                "d5": "p",
                "e1": "K",
                "e8": "k",
            ],
            enPassant: "d6"
        )
        let move = engine.move(
            from: TestPosition.square("e5"),
            to: TestPosition.square("d6"),
            on: state
        )

        #expect(move?.isEnPassant == true)
        let next = engine.apply(move!, to: state)
        #expect(next.board.piece(at: TestPosition.square("d6"))?.type == .pawn)
        #expect(next.board.piece(at: TestPosition.square("d6"))?.color == .white)
        #expect(next.board.piece(at: TestPosition.square("d5")) == nil)
        #expect(next.board.piece(at: TestPosition.square("e5")) == nil)
        #expect(next.enPassantSquare == nil)
    }

    @Test func enPassantThatExposesOwnKingIsIllegal() {
        let state = TestPosition.state(
            [
                "a5": "K",
                "b5": "P",
                "c5": "p",
                "h5": "q",
                "e8": "k",
            ],
            enPassant: "c6"
        )
        let moves = engine.legalMoves(from: TestPosition.square("b5"), in: state)

        #expect(!moves.containsMove(from: "b5", to: "c6"))
        #expect(!moves.contains(where: { $0.isEnPassant }))
    }

    @Test func allFourPromotionChoicesAreGenerated() {
        let state = TestPosition.state([
            "a7": "P",
            "e1": "K",
            "e8": "k",
        ])
        let moves = engine.legalMoves(from: TestPosition.square("a7"), in: state)
        let promotions = Set(moves.compactMap(\.promotion))

        #expect(promotions == Set(ChessPieceType.promotionTypes))
        #expect(moves.allSatisfy { $0.to.algebraic == "a8" })
        #expect(moves.count == 4)
    }

    @Test func promotionCaptureHasAllFourChoices() {
        let state = TestPosition.state([
            "a7": "P",
            "b8": "r",
            "e1": "K",
            "e8": "k",
        ])
        let moves = engine.legalMoves(from: TestPosition.square("a7"), in: state)
        let capturePromotions = moves.filter { $0.to.algebraic == "b8" }

        #expect(capturePromotions.count == 4)
        #expect(capturePromotions.allSatisfy { $0.isCapture })
        #expect(Set(capturePromotions.compactMap(\.promotion)) == Set(ChessPieceType.promotionTypes))

        let queenPromotion = capturePromotions.first { $0.promotion == .queen }!
        let next = engine.apply(queenPromotion, to: state)
        #expect(next.board.piece(at: TestPosition.square("b8"))?.type == .queen)
        #expect(next.board.piece(at: TestPosition.square("b8"))?.color == .white)
        #expect(next.board.piece(at: TestPosition.square("a7")) == nil)
    }
}
