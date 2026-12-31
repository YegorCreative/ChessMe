import Foundation

extension LessonCatalog {
    static let queen = ChessLesson(
        id: "queen",
        title: "The Queen",
        summary: "The most mobile piece — rook and bishop together.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "queen-move",
                prompt: "Move the queen.",
                coaching: "The queen moves like a rook or a bishop: straight, or on a diagonal.",
                position: BoardBuilder.state([
                    "d4": "Q",
                    "g1": "K",
                    "b8": "k",
                ]),
                movablePiece: BoardBuilder.square("d4"),
                objective: .anyLegalMove,
                successMessage: "Straight or diagonal. That is her whole range.",
                hints: [
                    LessonHint(text: "A plus and an X, from the same square.", highlightSquares: [BoardBuilder.square("d4")]),
                    LessonHint(
                        text: "d5 is a rook step. e5 is a bishop step.",
                        highlightSquares: [BoardBuilder.square("d5"), BoardBuilder.square("e5")]
                    ),
                ]
            ),
            LessonStep(
                id: "queen-file",
                prompt: "Send the queen the length of the file.",
                coaching: "On an open file she travels as far as a rook.",
                position: BoardBuilder.state([
                    "d1": "Q",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("d1"),
                objective: .landOn([BoardBuilder.square("d8")]),
                successMessage: "The whole file, in one move.",
                hints: [
                    LessonHint(text: "Stay on the d-file.", highlightSquares: [BoardBuilder.square("d1")]),
                    LessonHint(text: "The far square is d8.", highlightSquares: [BoardBuilder.square("d8")]),
                ]
            ),
            LessonStep(
                id: "queen-diagonal",
                prompt: "Cross the long diagonal.",
                coaching: "The same piece also travels like a bishop.",
                position: BoardBuilder.state([
                    "a1": "Q",
                    "b1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("a1"),
                objective: .landOn([BoardBuilder.square("h8")]),
                successMessage: "Corner to corner. Rook and bishop, in one piece.",
                hints: [
                    LessonHint(text: "This diagonal is the bishop’s path.", highlightSquares: [BoardBuilder.square("a1")]),
                    LessonHint(text: "The far corner is h8.", highlightSquares: [BoardBuilder.square("h8")]),
                ]
            ),
            LessonStep(
                id: "queen-around",
                prompt: "The file is closed. Take the pawn another way.",
                coaching: "When one line is blocked, the queen still has the other.",
                position: BoardBuilder.state([
                    "d4": "Q",
                    "d6": "P",
                    "h8": "p",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("d4"),
                objective: .capture(BoardBuilder.square("h8")),
                successMessage: "The file was hers, until her own pawn closed it. The diagonal was still open.",
                hints: [
                    LessonHint(text: "Your pawn on d6 blocks the file.", highlightSquares: [BoardBuilder.square("d6")]),
                    LessonHint(text: "The pawn on h8 sits on the diagonal.", highlightSquares: [BoardBuilder.square("h8")]),
                ]
            ),
        ]
    )

    static let king = ChessLesson(
        id: "king",
        title: "The King",
        summary: "The piece the whole game is about.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "king-one",
                prompt: "Move the king.",
                coaching: "The king moves one square, in any direction.",
                position: BoardBuilder.state([
                    "e4": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .anyLegalMove,
                successMessage: "One square. No more, unless he is castling.",
                hints: [
                    LessonHint(text: "Any neighboring square.", highlightSquares: [BoardBuilder.square("e4")]),
                    LessonHint(
                        text: "d5, e5, and f5 are all one step.",
                        highlightSquares: [BoardBuilder.square("d5"), BoardBuilder.square("e5"), BoardBuilder.square("f5")]
                    ),
                ]
            ),
            LessonStep(
                id: "king-out",
                prompt: "Step off the file. The king cannot stay in check.",
                coaching: "A rook attacks the whole file. The king has to leave it.",
                position: BoardBuilder.state([
                    "e4": "K",
                    "e8": "r",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .anyLegalMove,
                successMessage: "Off the file. A king that stays in check has not moved legally.",
                hints: [
                    LessonHint(text: "Every square on the e-file is attacked.", highlightSquares: [BoardBuilder.square("e4"), BoardBuilder.square("e5")]),
                    LessonHint(
                        text: "d4 and f4 are beside the file.",
                        highlightSquares: [BoardBuilder.square("d4"), BoardBuilder.square("f4")]
                    ),
                ]
            ),
            LessonStep(
                id: "king-take",
                prompt: "Take the pawn.",
                coaching: "The king captures like any other piece: by landing on the square. It has to be one step away, and safe.",
                position: BoardBuilder.state([
                    "e4": "K",
                    "d5": "p",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .capture(BoardBuilder.square("d5")),
                successMessage: "One step onto the pawn. Captured.",
                hints: [
                    LessonHint(text: "The pawn is a single step away.", highlightSquares: [BoardBuilder.square("d5")]),
                    LessonHint(text: "Land on d5.", highlightSquares: [BoardBuilder.square("d5")]),
                ]
            ),
            LessonStep(
                id: "king-protected",
                prompt: "The pawn is protected. Step somewhere safe.",
                coaching: "The king cannot capture a piece that another piece defends.",
                position: BoardBuilder.state([
                    "e4": "K",
                    "d5": "p",
                    "c6": "p",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .landOn([BoardBuilder.square("e5"), BoardBuilder.square("f5"), BoardBuilder.square("f4"), BoardBuilder.square("f3"), BoardBuilder.square("e3"), BoardBuilder.square("d3"), BoardBuilder.square("d4")]),
                successMessage: "d5 looks close, but the pawn on c6 defends it.",
                hints: [
                    LessonHint(text: "c6 watches d5.", highlightSquares: [BoardBuilder.square("c6"), BoardBuilder.square("d5")]),
                    LessonHint(text: "e5 is a quiet step away.", highlightSquares: [BoardBuilder.square("e5")]),
                ]
            ),
        ]
    )

    static let pawn = ChessLesson(
        id: "pawn",
        title: "The Pawn",
        summary: "Short steps, long ambitions.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "pawn-one",
                prompt: "Move the pawn one square.",
                coaching: "A pawn’s ordinary move is one square straight ahead.",
                position: BoardBuilder.state([
                    "e2": "P",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("e2"),
                objective: .landOn([BoardBuilder.square("e3")]),
                successMessage: "One square forward. Pawns do not move backward.",
                hints: [
                    LessonHint(text: "Forward, not sideways.", highlightSquares: [BoardBuilder.square("e2")]),
                    LessonHint(text: "The next square is e3.", highlightSquares: [BoardBuilder.square("e3")]),
                ]
            ),
            LessonStep(
                id: "pawn-two",
                prompt: "Move the pawn two squares.",
                coaching: "From its starting rank, a pawn may advance two squares. Only then.",
                position: BoardBuilder.state([
                    "e2": "P",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("e2"),
                objective: .landOn([BoardBuilder.square("e4")]),
                successMessage: "Two squares, and only because it had not moved yet.",
                hints: [
                    LessonHint(text: "This pawn is still on its starting square.", highlightSquares: [BoardBuilder.square("e2")]),
                    LessonHint(text: "e4 is two squares ahead.", highlightSquares: [BoardBuilder.square("e4")]),
                ]
            ),
            LessonStep(
                id: "pawn-later",
                prompt: "Move the pawn.",
                coaching: "Once a pawn has left the starting rank, one square is all it gets.",
                position: BoardBuilder.state([
                    "e3": "P",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("e3"),
                objective: .landOn([BoardBuilder.square("e4")]),
                successMessage: "The two-square step is gone. One square from here on.",
                hints: [
                    LessonHint(text: "e3 is not the starting rank.", highlightSquares: [BoardBuilder.square("e3")]),
                    LessonHint(text: "e4 is the only forward step.", highlightSquares: [BoardBuilder.square("e4")]),
                ]
            ),
            LessonStep(
                id: "pawn-capture",
                prompt: "Take the pawn.",
                coaching: "Pawns move straight. They capture on the diagonal.",
                position: BoardBuilder.state([
                    "e4": "P",
                    "d5": "p",
                    "e5": "p",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e4"),
                objective: .capture(BoardBuilder.square("d5")),
                successMessage: "Diagonal capture. The pawn straight ahead was never a target.",
                hints: [
                    LessonHint(text: "The pawn on e5 blocks the file. It is not a capture.", highlightSquares: [BoardBuilder.square("e5")]),
                    LessonHint(text: "Take on d5.", highlightSquares: [BoardBuilder.square("d5")]),
                ]
            ),
        ]
    )

    static let capturing = ChessLesson(
        id: "capturing",
        title: "Capturing",
        summary: "Landing on an opponent’s square.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "capture-rook",
                prompt: "Take the knight with the rook.",
                coaching: "A capture is not a separate kind of move. You land on the other piece, and it leaves the board.",
                position: BoardBuilder.state([
                    "a1": "R",
                    "a6": "n",
                    "g1": "K",
                    "h8": "k",
                ]),
                movablePiece: BoardBuilder.square("a1"),
                objective: .capture(BoardBuilder.square("a6")),
                successMessage: "Same straight move. The knight was standing on the square.",
                hints: [
                    LessonHint(text: "The knight is on the rook’s file.", highlightSquares: [BoardBuilder.square("a6")]),
                    LessonHint(text: "Land on a6.", highlightSquares: [BoardBuilder.square("a6")]),
                ]
            ),
            LessonStep(
                id: "capture-bishop",
                prompt: "Take the pawn with the bishop.",
                coaching: "Whatever the piece, the capture square is the one the opponent occupies.",
                position: BoardBuilder.state([
                    "c1": "B",
                    "f4": "p",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("c1"),
                objective: .capture(BoardBuilder.square("f4")),
                successMessage: "Onto the pawn. Captured.",
                hints: [
                    LessonHint(text: "Follow the diagonal.", highlightSquares: [BoardBuilder.square("c1")]),
                    LessonHint(text: "The pawn is on f4.", highlightSquares: [BoardBuilder.square("f4")]),
                ]
            ),
            LessonStep(
                id: "capture-knight",
                prompt: "Jump in and take the pawn.",
                coaching: "The knight captures with the same L it uses to move. It lands on the piece. It does not leap past it.",
                position: BoardBuilder.state([
                    "b1": "N",
                    "c3": "p",
                    "a2": "P",
                    "b2": "P",
                    "c2": "P",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("b1"),
                objective: .capture(BoardBuilder.square("c3")),
                successMessage: "Over the pawns, onto the piece. That is a knight capture.",
                hints: [
                    LessonHint(text: "The wall of pawns does not matter.", highlightSquares: [BoardBuilder.square("b1")]),
                    LessonHint(text: "c3 is the L.", highlightSquares: [BoardBuilder.square("c3")]),
                ]
            ),
            LessonStep(
                id: "capture-own",
                prompt: "Take the black pawn, not your own.",
                coaching: "You can never capture a piece of your own color.",
                position: BoardBuilder.state([
                    "d4": "R",
                    "d6": "P",
                    "a4": "p",
                    "g1": "K",
                    "h8": "k",
                ]),
                movablePiece: BoardBuilder.square("d4"),
                objective: .capture(BoardBuilder.square("a4")),
                successMessage: "Your pawn stays. Their pawn goes.",
                hints: [
                    LessonHint(text: "d6 is yours. The rook cannot land there.", highlightSquares: [BoardBuilder.square("d6")]),
                    LessonHint(text: "The black pawn is on a4.", highlightSquares: [BoardBuilder.square("a4")]),
                ]
            ),
        ]
    )

    static let check = ChessLesson(
        id: "check",
        title: "Check",
        summary: "When the king is attacked.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "check-rook",
                prompt: "Put the king in check with the rook.",
                coaching: "Check means the king is attacked. The game cannot continue until that attack is answered.",
                position: BoardBuilder.state([
                    "a4": "R",
                    "g1": "K",
                    "e8": "k",
                ]),
                movablePiece: BoardBuilder.square("a4"),
                objective: .giveCheck,
                successMessage: "The rook now attacks the king along the file. That is check.",
                hints: [
                    LessonHint(text: "The king is on the e-file.", highlightSquares: [BoardBuilder.square("e8")]),
                    LessonHint(text: "Bring the rook onto that file.", highlightSquares: [BoardBuilder.square("e4")]),
                ]
            ),
            LessonStep(
                id: "check-bishop",
                prompt: "Check the king with the bishop.",
                coaching: "Any piece can give check, as long as its move attacks the king.",
                position: BoardBuilder.state([
                    "c4": "B",
                    "g1": "K",
                    "e8": "k",
                ]),
                movablePiece: BoardBuilder.square("c4"),
                objective: .giveCheck,
                successMessage: "The bishop attacks the king on the diagonal. Check.",
                hints: [
                    LessonHint(text: "Look for the diagonal that reaches the king.", highlightSquares: [BoardBuilder.square("c4"), BoardBuilder.square("e8")]),
                    LessonHint(text: "f7 is beside the king.", highlightSquares: [BoardBuilder.square("f7")]),
                ]
            ),
            LessonStep(
                id: "check-knight",
                prompt: "Check the king with the knight.",
                coaching: "A knight checks with the same L. Distance and blocking pieces do not save the king.",
                position: BoardBuilder.state([
                    "g4": "N",
                    "g1": "K",
                    "e8": "k",
                ]),
                movablePiece: BoardBuilder.square("g4"),
                objective: .giveCheck,
                successMessage: "An L onto a square that attacks the king. Check.",
                hints: [
                    LessonHint(text: "Find an L that attacks e8.", highlightSquares: [BoardBuilder.square("e8")]),
                    LessonHint(text: "f6 attacks the king.", highlightSquares: [BoardBuilder.square("f6")]),
                ]
            ),
            LessonStep(
                id: "check-answer",
                prompt: "Your king is in check. Step out of it.",
                coaching: "Check must be answered at once: move the king, capture the attacker, or block the line.",
                position: BoardBuilder.state([
                    "e1": "K",
                    "e8": "r",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e1"),
                objective: .anyLegalMove,
                successMessage: "Off the file. The check is answered.",
                hints: [
                    LessonHint(text: "The rook attacks every square on the e-file.", highlightSquares: [BoardBuilder.square("e1"), BoardBuilder.square("e2")]),
                    LessonHint(text: "f1 and d1 are both safe.", highlightSquares: [BoardBuilder.square("f1"), BoardBuilder.square("d1")]),
                ]
            ),
        ]
    )

    static let checkmate = ChessLesson(
        id: "checkmate",
        title: "Checkmate",
        summary: "The king has no escape.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "mate-rank",
                prompt: "Mate the king on the back rank.",
                coaching: "Checkmate is check that cannot be answered. No capture, no block, no flight square.",
                position: BoardBuilder.state([
                    "h1": "R",
                    "g1": "K",
                    "a8": "k",
                    "a7": "p",
                    "b7": "p",
                ]),
                movablePiece: BoardBuilder.square("h1"),
                objective: .checkmate,
                successMessage: "The rook attacks the king, and the pawns close the only doors. Mate.",
                hints: [
                    LessonHint(text: "The king is stuck behind its own pawns.", highlightSquares: [BoardBuilder.square("a7"), BoardBuilder.square("b7")]),
                    LessonHint(text: "The 8th rank is the rook’s line. h8.", highlightSquares: [BoardBuilder.square("h8")]),
                ]
            ),
            LessonStep(
                id: "mate-queen",
                prompt: "Mate with the queen. She has to be protected.",
                coaching: "A queen beside the king is mate only when the king cannot take her.",
                position: BoardBuilder.state([
                    "b6": "Q",
                    "c6": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("b6"),
                objective: .checkmate,
                successMessage: "The queen gives check, and your king defends her. No capture, no escape.",
                hints: [
                    LessonHint(text: "Your king on c6 watches b7.", highlightSquares: [BoardBuilder.square("c6"), BoardBuilder.square("b7")]),
                    LessonHint(text: "Move the queen to b7.", highlightSquares: [BoardBuilder.square("b7")]),
                ]
            ),
            LessonStep(
                id: "mate-not-stalemate",
                prompt: "Mate the king. Do not leave it with no move and no check.",
                coaching: "If the king is not in check, but has no legal move, the game is a draw by stalemate.",
                position: BoardBuilder.state([
                    "b6": "Q",
                    "c6": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("b6"),
                objective: .checkmate,
                successMessage: "Check, and no way out. That is mate — not stalemate.",
                hints: [
                    LessonHint(text: "One queen move takes the last squares without giving check. Avoid it.", highlightSquares: [BoardBuilder.square("b6")]),
                    LessonHint(text: "b7 is check, and your king protects the queen.", highlightSquares: [BoardBuilder.square("b7")]),
                ]
            ),
        ]
    )

    static let castling = ChessLesson(
        id: "castling",
        title: "Castling",
        summary: "The king’s special two-square move.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "castle-king",
                prompt: "Castle kingside.",
                coaching: "Castling moves the king two squares toward a rook, and that rook jumps to the other side of the king.",
                position: BoardBuilder.state(
                    [
                        "e1": "K",
                        "h1": "R",
                        "a1": "R",
                        "a8": "k",
                    ],
                    castlingRights: .white
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .landOn([BoardBuilder.square("g1")]),
                successMessage: "King to g1. The rook comes to f1. One move, two pieces.",
                hints: [
                    LessonHint(text: "Kingside is toward the rook on h1.", highlightSquares: [BoardBuilder.square("h1")]),
                    LessonHint(text: "The king lands on g1.", highlightSquares: [BoardBuilder.square("g1")]),
                ]
            ),
            LessonStep(
                id: "castle-queen",
                prompt: "Castle queenside.",
                coaching: "The other rook works the same way. The king still moves two squares.",
                position: BoardBuilder.state(
                    [
                        "e1": "K",
                        "h1": "R",
                        "a1": "R",
                        "a8": "k",
                    ],
                    castlingRights: .white
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .landOn([BoardBuilder.square("c1")]),
                successMessage: "King to c1. The rook from a1 now stands on d1.",
                hints: [
                    LessonHint(text: "Queenside is toward the rook on a1.", highlightSquares: [BoardBuilder.square("a1")]),
                    LessonHint(text: "The king lands on c1.", highlightSquares: [BoardBuilder.square("c1")]),
                ]
            ),
            LessonStep(
                id: "castle-blocked",
                prompt: "Kingside is blocked. Castle the other way.",
                coaching: "Every square between the king and the rook has to be empty.",
                position: BoardBuilder.state(
                    [
                        "e1": "K",
                        "h1": "R",
                        "a1": "R",
                        "f1": "P",
                        "a8": "k",
                    ],
                    castlingRights: .white
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .landOn([BoardBuilder.square("c1")]),
                successMessage: "The pawn on f1 closed kingside. Queenside was clear.",
                hints: [
                    LessonHint(text: "Your pawn occupies f1.", highlightSquares: [BoardBuilder.square("f1")]),
                    LessonHint(text: "Castle to c1.", highlightSquares: [BoardBuilder.square("c1")]),
                ]
            ),
            LessonStep(
                id: "castle-check",
                prompt: "You are in check. Move the king — castling is not allowed.",
                coaching: "You cannot castle out of check, through check, or into check.",
                position: BoardBuilder.state(
                    [
                        "e1": "K",
                        "h1": "R",
                        "a1": "R",
                        "e8": "r",
                        "a8": "k",
                    ],
                    castlingRights: .white
                ),
                movablePiece: BoardBuilder.square("e1"),
                objective: .anyLegalMove,
                successMessage: "The king stepped aside. Castling waits until he is safe.",
                hints: [
                    LessonHint(text: "The rook on e8 is the check.", highlightSquares: [BoardBuilder.square("e8"), BoardBuilder.square("e1")]),
                    LessonHint(text: "f1 and d1 both leave the file.", highlightSquares: [BoardBuilder.square("f1"), BoardBuilder.square("d1")]),
                ]
            ),
        ]
    )

    static let promotion = ChessLesson(
        id: "promotion",
        title: "Promotion",
        summary: "A pawn’s last rank.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "promote-push",
                prompt: "Take the pawn to the last rank.",
                coaching: "A pawn that reaches the last rank is promoted. It becomes a queen, rook, bishop, or knight. Here it becomes a queen.",
                position: BoardBuilder.state([
                    "e7": "P",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e7"),
                objective: .landOn([BoardBuilder.square("e8")]),
                successMessage: "The pawn is gone. A queen stands on e8.",
                hints: [
                    LessonHint(text: "One step remains.", highlightSquares: [BoardBuilder.square("e7")]),
                    LessonHint(text: "e8 is the last rank.", highlightSquares: [BoardBuilder.square("e8")]),
                ]
            ),
            LessonStep(
                id: "promote-capture",
                prompt: "Capture on the last rank.",
                coaching: "A capturing pawn promotes too. The capture and the new piece happen in the same move.",
                position: BoardBuilder.state([
                    "e7": "P",
                    "d8": "n",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e7"),
                objective: .capture(BoardBuilder.square("d8")),
                successMessage: "The knight is taken, and the pawn promotes. A queen on d8.",
                hints: [
                    LessonHint(text: "Promotion can be a capture.", highlightSquares: [BoardBuilder.square("d8")]),
                    LessonHint(text: "Land on d8.", highlightSquares: [BoardBuilder.square("d8")]),
                ]
            ),
            LessonStep(
                id: "promote-not-yet",
                prompt: "Move the pawn forward. The last rank is still one step away.",
                coaching: "Promotion happens only on the last rank. Until then, it is still a pawn.",
                position: BoardBuilder.state([
                    "e6": "P",
                    "g1": "K",
                    "a8": "k",
                ]),
                movablePiece: BoardBuilder.square("e6"),
                objective: .landOn([BoardBuilder.square("e7")]),
                successMessage: "Still a pawn. The next move can promote.",
                hints: [
                    LessonHint(text: "e6 is not the last rank.", highlightSquares: [BoardBuilder.square("e6")]),
                    LessonHint(text: "Step to e7.", highlightSquares: [BoardBuilder.square("e7")]),
                ]
            ),
        ]
    )

    static let enPassant = ChessLesson(
        id: "en-passant",
        title: "En Passant",
        summary: "The pawn capture that happens in passing.",
        isAuthored: true,
        steps: [
            LessonStep(
                id: "ep-take",
                prompt: "Capture the pawn en passant.",
                coaching: "If an enemy pawn moves two squares and lands beside you, you may capture it as if it had moved only one. You land on the square it passed through.",
                position: BoardBuilder.state(
                    [
                        "e5": "P",
                        "d5": "p",
                        "g1": "K",
                        "g8": "k",
                    ],
                    enPassant: "d6"
                ),
                movablePiece: BoardBuilder.square("e5"),
                objective: .capture(BoardBuilder.square("d6")),
                successMessage: "Your pawn went to d6. Their pawn is gone. That is en passant.",
                hints: [
                    LessonHint(text: "The black pawn just stepped from d7 to d5.", highlightSquares: [BoardBuilder.square("d5")]),
                    LessonHint(text: "Capture on the square it skipped: d6.", highlightSquares: [BoardBuilder.square("d6")]),
                ]
            ),
            LessonStep(
                id: "ep-choice",
                prompt: "Two captures are legal. Take en passant.",
                coaching: "En passant is a choice. A normal diagonal capture is still there.",
                position: BoardBuilder.state(
                    [
                        "e5": "P",
                        "d5": "p",
                        "f6": "p",
                        "g1": "K",
                        "g8": "k",
                    ],
                    enPassant: "d6"
                ),
                movablePiece: BoardBuilder.square("e5"),
                objective: .capture(BoardBuilder.square("d6")),
                successMessage: "d6, not f6. You took the pawn that had just passed by.",
                hints: [
                    LessonHint(text: "f6 is an ordinary capture.", highlightSquares: [BoardBuilder.square("f6")]),
                    LessonHint(text: "The passing pawn is taken on d6.", highlightSquares: [BoardBuilder.square("d6")]),
                ]
            ),
            LessonStep(
                id: "ep-passed",
                prompt: "The moment has passed. Move the pawn forward.",
                coaching: "En passant is legal only on the very next move. Wait, and the chance is gone.",
                position: BoardBuilder.state([
                    "e5": "P",
                    "d5": "p",
                    "g1": "K",
                    "g8": "k",
                ]),
                movablePiece: BoardBuilder.square("e5"),
                objective: .landOn([BoardBuilder.square("e6")]),
                successMessage: "Too late to take on d6. The pawn simply steps ahead.",
                hints: [
                    LessonHint(text: "There is no en passant square anymore.", highlightSquares: [BoardBuilder.square("d5")]),
                    LessonHint(text: "Push to e6.", highlightSquares: [BoardBuilder.square("e6")]),
                ]
            ),
        ]
    )
}
