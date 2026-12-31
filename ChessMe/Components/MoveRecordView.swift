import SwiftUI

struct MoveRecordView: View {
    let moves: [PlayedMove]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    if rows.isEmpty {
                        Text("No moves yet")
                            .font(.footnote.weight(.medium))
                            .chessSupportingText()
                            .padding(.horizontal, 4)
                    } else {
                        ForEach(rows) { row in
                            HStack(spacing: 6) {
                                Text("\(row.number).")
                                    .chessSupportingText()
                                Text(row.white)
                                    .chessPrimaryText()
                                if let black = row.black {
                                    Text(black)
                                        .chessPrimaryText()
                                }
                            }
                            .font(.footnote.monospaced())
                            .id(row.id)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
            .onChange(of: moves.count) { _, _ in
                scrollToEnd(proxy)
            }
            .onAppear {
                scrollToEnd(proxy)
            }
        }
        .chessGlassCard(cornerRadius: 16)
        .accessibilityLabel(accessibilityText)
    }

    private var rows: [Row] {
        var built: [Row] = []
        var index = 0
        if moves.first?.color == .black {
            built.append(Row(number: 1, white: "…", black: moves[0].san))
            index = 1
        }
        while index < moves.count {
            let white = moves[index].san
            let black = index + 1 < moves.count ? moves[index + 1].san : nil
            built.append(Row(number: built.count + 1, white: white, black: black))
            index += 2
        }
        return built
    }

    private var accessibilityText: String {
        guard !moves.isEmpty else {
            return "No moves yet"
        }
        return rows.map { row in
            if let black = row.black {
                return "\(row.number) \(row.white) \(black)"
            }
            return "\(row.number) \(row.white)"
        }.joined(separator: ", ")
    }

    private func scrollToEnd(_ proxy: ScrollViewProxy) {
        guard let last = rows.last else {
            return
        }
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(last.id, anchor: .trailing)
        }
    }

    private struct Row: Identifiable {
        let number: Int
        let white: String
        let black: String?
        var id: Int { number }
    }
}
