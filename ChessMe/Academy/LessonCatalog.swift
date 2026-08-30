import Foundation

enum LessonCatalog {
    static let rookID = "rook"
    static let bishopID = "bishop"
    static let knightID = "knight"

    static var learnThePieces: AcademyPathway {
        AcademyPathway(
            title: "Learn the Pieces",
            lessons: [
                rook,
                bishop,
                knight,
                placeholder(id: "queen", title: "The Queen", summary: "The most mobile piece — rook and bishop together."),
                placeholder(id: "king", title: "The King", summary: "The piece the whole game is about."),
                placeholder(id: "pawn", title: "The Pawn", summary: "Short steps, long ambitions."),
                placeholder(id: "capturing", title: "Capturing", summary: "Landing on an opponent’s square."),
                placeholder(id: "check", title: "Check", summary: "When the king is attacked."),
                placeholder(id: "checkmate", title: "Checkmate", summary: "The king has no escape."),
                placeholder(id: "castling", title: "Castling", summary: "The king’s special two-square move."),
                placeholder(id: "promotion", title: "Promotion", summary: "A pawn’s last rank."),
                placeholder(id: "en-passant", title: "En Passant", summary: "The pawn capture that happens in passing."),
            ]
        )
    }

    static func lesson(id: String) -> ChessLesson? {
        learnThePieces.lessons.first { $0.id == id }
    }

    private static func placeholder(id: String, title: String, summary: String) -> ChessLesson {
        ChessLesson(id: id, title: title, summary: summary, isAuthored: false, steps: [])
    }

    static let rook = ChessLesson(
        id: rookID,
        title: "The Rook",
        summary: "Straight lines. No jumping.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "rook-lines",
                prompt: "Move the rook.",
                coaching: "The rook moves in straight lines.",
                position: BoardBuilder.state([
                    "d4": "R",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("d4"),
                objective: .anyLegalMove,
                successMessage: "Just like that — along a rank or a file.",
                hints: [
                    LessonHint(text: "Imagine a plus sign from the rook.", highlightSquares: [BoardBuilder.square("d4")]),
                    LessonHint(
                        text: "Any square on the d-file or the 4th rank.",
                        highlightSquares: [
                            BoardBuilder.square("d5"),
                            BoardBuilder.square("d6"),
                            BoardBuilder.square("e4"),
                            BoardBuilder.square("c4"),
                            BoardBuilder.square("d3"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "rook-distance",
                prompt: "Send the rook all the way up the file.",
                coaching: "It can travel as far as the path is clear.",
                position: BoardBuilder.state([
                    "a2": "R",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("a2"),
                objective: .landOn([BoardBuilder.square("a8")]),
                successMessage: "The whole file. Distance is not a problem.",
                hints: [
                    LessonHint(text: "Stay on the a-file.", highlightSquares: [BoardBuilder.square("a2")]),
                    LessonHint(text: "The last square on that file is a8.", highlightSquares: [BoardBuilder.square("a8")]),
                ]
            ),
            LessonStep(
                id: "rook-block",
                prompt: "The file is closed. Find another way.",
                coaching: "A rook cannot jump over a piece.",
                position: BoardBuilder.state([
                    "a4": "R",
                    "a6": "P",
                    "d4": "p",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("a4"),
                objective: .capture(BoardBuilder.square("d4")),
                successMessage: "The file was closed. The rank was open.",
                hints: [
                    LessonHint(text: "Your own pawn is sitting on a6.", highlightSquares: [BoardBuilder.square("a6")]),
                    LessonHint(text: "Slide across the 4th rank instead.", highlightSquares: [BoardBuilder.square("d4")]),
                ]
            ),
            LessonStep(
                id: "rook-capture",
                prompt: "Take the knight.",
                coaching: "Rooks capture by landing on a piece — still in a straight line.",
                position: BoardBuilder.state([
                    "c3": "R",
                    "c7": "n",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("c3"),
                objective: .capture(BoardBuilder.square("c7")),
                successMessage: "Same move as always. The knight was simply in the way.",
                hints: [
                    LessonHint(text: "The knight is on the same file.", highlightSquares: [BoardBuilder.square("c7")]),
                    LessonHint(text: "Land on c7.", highlightSquares: [BoardBuilder.square("c7")]),
                ]
            ),
            LessonStep(
                id: "rook-not-diagonal",
                prompt: "Capture the pawn that the rook can actually reach.",
                coaching: "Rooks never capture on a diagonal.",
                position: BoardBuilder.state([
                    "e4": "R",
                    "d5": "p",
                    "e7": "p",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .capture(BoardBuilder.square("e7")),
                successMessage: "Straight capture. The other pawn was on a diagonal — not a rook’s job.",
                hints: [
                    LessonHint(text: "One pawn sits on the file. The other sits on a diagonal.", highlightSquares: [BoardBuilder.square("e4")]),
                    LessonHint(text: "Take the pawn on e7.", highlightSquares: [BoardBuilder.square("e7")]),
                ]
            ),
        ]
    )

    static let bishop = ChessLesson(
        id: bishopID,
        title: "The Bishop",
        summary: "Diagonals. One color, always.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "bishop-diag",
                prompt: "Move the bishop.",
                coaching: "The bishop moves on the diagonal.",
                position: BoardBuilder.state([
                    "e4": "B",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .anyLegalMove,
                successMessage: "A slanted line. That is the bishop’s whole world.",
                hints: [
                    LessonHint(text: "Think of an X from the bishop, not a plus.", highlightSquares: [BoardBuilder.square("e4")]),
                    LessonHint(
                        text: "Try a nearby diagonal square.",
                        highlightSquares: [
                            BoardBuilder.square("d5"),
                            BoardBuilder.square("f5"),
                            BoardBuilder.square("d3"),
                            BoardBuilder.square("f3"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "bishop-color",
                prompt: "Move this bishop to another dark square.",
                coaching: "A bishop stays on the same color for the entire game.",
                position: BoardBuilder.state([
                    "c1": "B",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("c1"),
                objective: .anyLegalMove,
                successMessage: "It will never stand on a light square.",
                hints: [
                    LessonHint(text: "c1 is dark. Every legal move stays dark.", highlightSquares: [BoardBuilder.square("c1")]),
                    LessonHint(
                        text: "a3, d2, e3, f4 — all dark.",
                        highlightSquares: [
                            BoardBuilder.square("a3"),
                            BoardBuilder.square("e3"),
                            BoardBuilder.square("f4"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "bishop-distance",
                prompt: "Travel the long diagonal.",
                coaching: "If the path is empty, the bishop can cross the whole board.",
                position: BoardBuilder.state([
                    "a1": "B",
                    "b1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("a1"),
                objective: .landOn([BoardBuilder.square("h8")]),
                successMessage: "Corner to corner. One color, one line.",
                hints: [
                    LessonHint(text: "Stay on the dark diagonal from a1.", highlightSquares: [BoardBuilder.square("a1")]),
                    LessonHint(text: "The far end is h8.", highlightSquares: [BoardBuilder.square("h8")]),
                ]
            ),
            LessonStep(
                id: "bishop-block",
                prompt: "The long diagonal is closed. Use the other one.",
                coaching: "Bishops cannot jump.",
                position: BoardBuilder.state([
                    "c1": "B",
                    "e3": "P",
                    "a3": "p",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("c1"),
                objective: .capture(BoardBuilder.square("a3")),
                successMessage: "One diagonal was blocked. The other was free.",
                hints: [
                    LessonHint(text: "Your pawn on e3 is in the way.", highlightSquares: [BoardBuilder.square("e3")]),
                    LessonHint(text: "Take the pawn on a3.", highlightSquares: [BoardBuilder.square("a3")]),
                ]
            ),
            LessonStep(
                id: "bishop-capture",
                prompt: "Take the knight.",
                coaching: "Bishops capture on the diagonal — by landing on the piece.",
                position: BoardBuilder.state([
                    "b2": "B",
                    "f6": "n",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("b2"),
                objective: .capture(BoardBuilder.square("f6")),
                successMessage: "Along the diagonal, onto the square. Captured.",
                hints: [
                    LessonHint(text: "The knight shares this bishop’s color.", highlightSquares: [BoardBuilder.square("f6")]),
                    LessonHint(text: "Land on f6.", highlightSquares: [BoardBuilder.square("f6")]),
                ]
            ),
        ]
    )

    static let knight = ChessLesson(
        id: knightID,
        title: "The Knight",
        summary: "The L. The only jumper.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "knight-l",
                prompt: "Move the knight.",
                coaching: "The knight moves in an L.",
                position: BoardBuilder.state([
                    "e4": "N",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .anyLegalMove,
                successMessage: "Two squares one way, then one to the side.",
                hints: [
                    LessonHint(text: "Not a straight line. An L.", highlightSquares: [BoardBuilder.square("e4")]),
                    LessonHint(
                        text: "From e4, d6 and f6 are both L’s.",
                        highlightSquares: [
                            BoardBuilder.square("d6"),
                            BoardBuilder.square("f6"),
                            BoardBuilder.square("c5"),
                            BoardBuilder.square("g5"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "knight-corner",
                prompt: "Move the knight out of the corner.",
                coaching: "From a corner, the L has only two places to land.",
                position: BoardBuilder.state([
                    "a1": "N",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("a1"),
                objective: .landOn([
                    BoardBuilder.square("b3"),
                    BoardBuilder.square("c2"),
                ]),
                successMessage: "Only two L’s from a1. The knight is often quieter in a corner.",
                hints: [
                    LessonHint(text: "Count two and one from a1.", highlightSquares: [BoardBuilder.square("a1")]),
                    LessonHint(
                        text: "b3 or c2.",
                        highlightSquares: [
                            BoardBuilder.square("b3"),
                            BoardBuilder.square("c2"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "knight-jump",
                prompt: "The pawns are in the way. Jump anyway.",
                coaching: "The knight is the only piece that can jump over others.",
                position: BoardBuilder.state([
                    "b1": "N",
                    "a2": "P",
                    "b2": "P",
                    "c2": "P",
                    "d2": "P",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("b1"),
                objective: .landOn([
                    BoardBuilder.square("a3"),
                    BoardBuilder.square("c3"),
                ]),
                successMessage: "Nothing blocks a knight. Only the L matters.",
                hints: [
                    LessonHint(text: "Other pieces would be trapped. The knight isn’t.", highlightSquares: [BoardBuilder.square("b1")]),
                    LessonHint(
                        text: "a3 and c3 are both L’s over the pawns.",
                        highlightSquares: [
                            BoardBuilder.square("a3"),
                            BoardBuilder.square("c3"),
                        ]
                    ),
                ]
            ),
            LessonStep(
                id: "knight-capture",
                prompt: "Take the pawn with the knight.",
                coaching: "Knights capture with the same L — they land on the piece.",
                position: BoardBuilder.state([
                    "e4": "N",
                    "d6": "p",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .capture(BoardBuilder.square("d6")),
                successMessage: "An L onto the pawn. Captured.",
                hints: [
                    LessonHint(text: "Find the L that lands on the pawn.", highlightSquares: [BoardBuilder.square("d6")]),
                    LessonHint(text: "d6 is two forward and one left.", highlightSquares: [BoardBuilder.square("d6")]),
                ]
            ),
        ]
    )
}
