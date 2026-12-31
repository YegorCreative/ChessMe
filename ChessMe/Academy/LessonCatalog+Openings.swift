import Foundation

extension LessonCatalog {
    static let openingCenter = ChessLesson(
        id: "opening-center",
        title: "The Center",
        summary: "The first move should claim the middle.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "opening-e4",
                prompt: "Advance the king’s pawn two squares.",
                coaching: "e4 and d4 are the center. A first pawn belongs on one of them.",
                position: OpeningBoards.start(),
                movablePiece: BoardBuilder.square("e2"),
                objective: .landOn([BoardBuilder.square("e4")]),
                successMessage: "Two squares. You now look at d5 and f5.",
                hints: [
                    LessonHint(text: "The king’s pawn starts on e2.", highlightSquares: [BoardBuilder.square("e2")]),
                    LessonHint(text: "e4 is two squares up the file.", highlightSquares: [BoardBuilder.square("e4")]),
                ],
                missMessage: "One square is quiet. Two squares claims the center."
            ),
            LessonStep(
                id: "opening-d4",
                prompt: "Claim the center with the other pawn.",
                coaching: "d4 is the other good first move. It looks straight at the middle.",
                position: OpeningBoards.start(),
                movablePiece: BoardBuilder.square("d2"),
                objective: .landOn([BoardBuilder.square("d4")]),
                successMessage: "d4. Same idea, the other central file.",
                hints: [
                    LessonHint(text: "The queen’s pawn starts on d2.", highlightSquares: [BoardBuilder.square("d2")]),
                    LessonHint(text: "Two squares forward is d4.", highlightSquares: [BoardBuilder.square("d4")]),
                ],
                missMessage: "One square is quiet. Two squares claims the center."
            ),
        ]
    )

    static let openingKnights = ChessLesson(
        id: "opening-knights",
        title: "Knights First",
        summary: "Bring the knights out before the queen.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "opening-nf3",
                prompt: "Develop the king’s knight toward the center.",
                coaching: "Knights like the middle. f3 watches e5 and d4.",
                position: OpeningBoards.changed(absent: ["e2", "e7"], placed: ["e4": "P", "e5": "p"]),
                movablePiece: BoardBuilder.square("g1"),
                objective: .landOn([BoardBuilder.square("f3")]),
                successMessage: "f3. The knight is out, and it eyes the black pawn.",
                hints: [
                    LessonHint(text: "The king’s knight starts on g1.", highlightSquares: [BoardBuilder.square("g1")]),
                    LessonHint(text: "The center square is f3, not h3.", highlightSquares: [BoardBuilder.square("f3")]),
                ],
                missMessage: "Toward the center. f3 watches e5. The rim does not."
            ),
            LessonStep(
                id: "opening-nc3",
                prompt: "Develop the other knight.",
                coaching: "One knight is a start. Both knights, before the queen moves.",
                position: OpeningBoards.changed(
                    absent: ["e2", "e7", "g1", "b8"],
                    placed: ["e4": "P", "e5": "p", "f3": "N", "c6": "n"]
                ),
                movablePiece: BoardBuilder.square("b1"),
                objective: .landOn([BoardBuilder.square("c3")]),
                successMessage: "c3. Both knights are working, and the queen is still home.",
                hints: [
                    LessonHint(text: "The queen’s knight is on b1.", highlightSquares: [BoardBuilder.square("b1")]),
                    LessonHint(text: "c3 looks at d5 and e4.", highlightSquares: [BoardBuilder.square("c3")]),
                ],
                missMessage: "c3 looks at the center. a3 and d2 leave the knight with less to do."
            ),
        ]
    )

    static let openingBishops = ChessLesson(
        id: "opening-bishops",
        title: "Bishops Next",
        summary: "Give each bishop a diagonal with a job.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "opening-bc4",
                prompt: "Develop the light-squared bishop.",
                coaching: "c4 aims at f7, the weakest square near the black king. b5 pressures the knight that defends e5.",
                position: OpeningBoards.changed(
                    absent: ["e2", "e7", "g1", "b8"],
                    placed: ["e4": "P", "e5": "p", "f3": "N", "c6": "n"]
                ),
                movablePiece: BoardBuilder.square("f1"),
                objective: .landOn([BoardBuilder.square("c4"), BoardBuilder.square("b5")]),
                successMessage: "The bishop is in the game, and it has a job.",
                hints: [
                    LessonHint(text: "The light-squared bishop starts on f1.", highlightSquares: [BoardBuilder.square("f1")]),
                    LessonHint(
                        text: "c4 or b5. Both develop. The edge squares do not.",
                        highlightSquares: [BoardBuilder.square("c4"), BoardBuilder.square("b5")]
                    ),
                ],
                missMessage: "Develop toward the center. c4 and b5 have a target. a6 and h3 do not."
            ),
            LessonStep(
                id: "opening-be3",
                prompt: "Develop the dark-squared bishop.",
                coaching: "The d-pawn has stepped up, so this bishop has a diagonal. e3 is solid. g5 puts pressure on.",
                position: OpeningBoards.changed(
                    absent: ["e2", "d2", "e7", "g1", "b1", "b8", "f1"],
                    placed: ["e4": "P", "d3": "P", "e5": "p", "f3": "N", "c3": "N", "c6": "n", "c4": "B"]
                ),
                movablePiece: BoardBuilder.square("c1"),
                objective: .landOn([BoardBuilder.square("e3"), BoardBuilder.square("g5")]),
                successMessage: "Both bishops are out. The king can castle next.",
                hints: [
                    LessonHint(text: "This bishop starts on c1.", highlightSquares: [BoardBuilder.square("c1")]),
                    LessonHint(
                        text: "e3 or g5.",
                        highlightSquares: [BoardBuilder.square("e3"), BoardBuilder.square("g5")]
                    ),
                ],
                missMessage: "e3 and g5 join the game. A bishop on d2 is still in the way."
            ),
        ]
    )

    static let openingCastle = ChessLesson(
        id: "opening-castle",
        title: "Castle Early",
        summary: "The king belongs behind a castled wall.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "opening-kingside",
                prompt: "Castle kingside.",
                coaching: "The pieces are out. Castle before you start an attack. The king steps two squares, and the rook comes across.",
                position: OpeningBoards.changed(
                    absent: ["e2", "d2", "e7", "g1", "b1", "b8", "f1"],
                    placed: ["e4": "P", "d3": "P", "e5": "p", "f3": "N", "c3": "N", "c6": "n", "c4": "B"]
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .landOn([BoardBuilder.square("g1")]),
                successMessage: "Castled. The king is off the open file, and the rook is ready.",
                hints: [
                    LessonHint(text: "f1 and g1 are empty. That is the castle path.", highlightSquares: [BoardBuilder.square("f1"), BoardBuilder.square("g1")]),
                    LessonHint(text: "Move the king from e1 to g1.", highlightSquares: [BoardBuilder.square("g1")]),
                ],
                missMessage: "Walking the king into the center is how games are lost. Castle."
            ),
        ]
    )

    static let openingQueen = ChessLesson(
        id: "opening-queen",
        title: "Leave the Queen",
        summary: "The queen comes out after the smaller pieces.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "opening-not-qh5",
                prompt: "Leave the queen. Develop the knight.",
                coaching: "An early queen gets chased, and you lose time. The knight on f3 does the same work with less risk.",
                position: OpeningBoards.changed(absent: ["e2", "e7"], placed: ["e4": "P", "e5": "p"]),
                movablePiece: BoardBuilder.square("g1"),
                objective: .landOn([BoardBuilder.square("f3")]),
                successMessage: "The queen stays home. The knight does the developing.",
                hints: [
                    LessonHint(text: "The queen on d1 can wait.", highlightSquares: [BoardBuilder.square("d1")]),
                    LessonHint(text: "The knight’s square is f3.", highlightSquares: [BoardBuilder.square("f3")]),
                ],
                missMessage: "f3 is the developing move. The rim is not."
            ),
            LessonStep(
                id: "opening-qe2",
                prompt: "Now the queen may take one quiet square.",
                coaching: "Knights, bishops, and the castle came first. One step to e2 connects her with the rest.",
                position: OpeningBoards.changed(
                    absent: ["e2", "d2", "e7", "g1", "b1", "b8", "f1", "e1", "h1"],
                    placed: [
                        "e4": "P", "d3": "P", "e5": "p",
                        "f3": "N", "c3": "N", "c6": "n",
                        "c4": "B", "g1": "K", "f1": "R",
                    ]
                ),
                movablePiece: BoardBuilder.square("d1"),
                objective: .landOn([BoardBuilder.square("e2")]),
                successMessage: "One quiet square. She is in the game without standing in the center alone.",
                hints: [
                    LessonHint(text: "The queen is still on d1.", highlightSquares: [BoardBuilder.square("d1")]),
                    LessonHint(text: "e2 sits beside the center.", highlightSquares: [BoardBuilder.square("e2")]),
                ],
                missMessage: "A long queen raid can wait. e2 is the quiet square."
            ),
        ]
    )

    static let openingItalian = ChessLesson(
        id: "opening-italian",
        title: "A Start to Repeat",
        summary: "Four moves you can play every game.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "italian-e4",
                prompt: "Start with the king’s pawn.",
                coaching: "Same first move, every time: two squares, into the center.",
                position: OpeningBoards.start(),
                movablePiece: BoardBuilder.square("e2"),
                objective: .landOn([BoardBuilder.square("e4")]),
                successMessage: "e4. The center is claimed.",
                hints: [
                    LessonHint(text: "The pawn on e2.", highlightSquares: [BoardBuilder.square("e2")]),
                    LessonHint(text: "Two squares, to e4.", highlightSquares: [BoardBuilder.square("e4")]),
                ],
                missMessage: "Two squares. e4, not e3."
            ),
            LessonStep(
                id: "italian-nf3",
                prompt: "Bring out the king’s knight.",
                coaching: "Black answered in the center. Develop the knight to f3.",
                position: OpeningBoards.changed(absent: ["e2", "e7"], placed: ["e4": "P", "e5": "p"]),
                movablePiece: BoardBuilder.square("g1"),
                objective: .landOn([BoardBuilder.square("f3")]),
                successMessage: "Nf3. It develops and attacks e5.",
                hints: [
                    LessonHint(text: "The knight on g1.", highlightSquares: [BoardBuilder.square("g1")]),
                    LessonHint(text: "f3.", highlightSquares: [BoardBuilder.square("f3")]),
                ],
                missMessage: "f3 attacks the pawn on e5. h3 does not."
            ),
            LessonStep(
                id: "italian-bc4",
                prompt: "Put the bishop on c4.",
                coaching: "The knight on c6 defended e5. Point the bishop at f7.",
                position: OpeningBoards.changed(
                    absent: ["e2", "e7", "g1", "b8"],
                    placed: ["e4": "P", "e5": "p", "f3": "N", "c6": "n"]
                ),
                movablePiece: BoardBuilder.square("f1"),
                objective: .landOn([BoardBuilder.square("c4")]),
                successMessage: "Bc4. The bishop aims at the square in front of the king.",
                hints: [
                    LessonHint(text: "The bishop on f1.", highlightSquares: [BoardBuilder.square("f1")]),
                    LessonHint(text: "The diagonal runs to c4.", highlightSquares: [BoardBuilder.square("c4")]),
                ],
                missMessage: "c4 is the square with a target. The other diagonals can wait."
            ),
            LessonStep(
                id: "italian-castle",
                prompt: "Castle.",
                coaching: "Pawn, knight, bishop. The king goes to safety before anything clever.",
                position: OpeningBoards.changed(
                    absent: ["e2", "e7", "g1", "b8", "f1", "g8"],
                    placed: ["e4": "P", "e5": "p", "f3": "N", "c6": "n", "c4": "B", "f6": "n"]
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .landOn([BoardBuilder.square("g1")]),
                successMessage: "Four moves. Center, knight, bishop, castle. You can play this every game.",
                hints: [
                    LessonHint(text: "The path g1 is clear.", highlightSquares: [BoardBuilder.square("f1"), BoardBuilder.square("g1")]),
                    LessonHint(text: "King from e1 to g1.", highlightSquares: [BoardBuilder.square("g1")]),
                ],
                missMessage: "Castle. The attack starts after the king is safe."
            ),
        ]
    )
}

private enum OpeningBoards {
    static func start() -> GameState {
        changed()
    }

    static func changed(absent: [String] = [], placed: [String: String] = [:]) -> GameState {
        var pieces = home
        for square in absent {
            pieces.removeValue(forKey: square)
        }
        for (square, piece) in placed {
            pieces[square] = piece
        }
        return BoardBuilder.state(pieces, castlingRights: .all)
    }

    private static let home: [String: String] = [
        "a1": "R", "b1": "N", "c1": "B", "d1": "Q", "e1": "K", "f1": "B", "g1": "N", "h1": "R",
        "a2": "P", "b2": "P", "c2": "P", "d2": "P", "e2": "P", "f2": "P", "g2": "P", "h2": "P",
        "a7": "p", "b7": "p", "c7": "p", "d7": "p", "e7": "p", "f7": "p", "g7": "p", "h7": "p",
        "a8": "r", "b8": "n", "c8": "b", "d8": "q", "e8": "k", "f8": "b", "g8": "n", "h8": "r",
    ]
}
