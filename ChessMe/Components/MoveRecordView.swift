import SwiftUI

struct MoveRecordView: View {
    let moves: [PlayedMove]
    @State private var showingHistory = false

    var body: some View {
        let all = rows
        Button {
            if !moves.isEmpty { showingHistory = true }
        } label: {
            Group {
                if all.isEmpty {
                    Text("No moves yet")
                        .font(.footnote.weight(.medium))
                        .chessSupportingText()
                } else {
                    ViewThatFits(in: .horizontal) {
                        summary(all, count: 6)
                        summary(all, count: 4)
                        summary(all, count: 3)
                        summary(all, count: 2)
                        summary(all, count: 1)
                        Text(moves.last?.san ?? "")
                            .font(.footnote.monospaced())
                            .chessPrimaryText()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .chessGlassCard(cornerRadius: 16)
        .accessibilityLabel(accessibilityText)
        .accessibilityHint(moves.isEmpty ? "" : "Shows all moves")
        .sheet(isPresented: $showingHistory) {
            NavigationStack {
                ZStack {
                    TableAtmosphere()
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(all) { row in
                                HStack(spacing: 12) {
                                    Text("\(row.number).")
                                        .chessSupportingText()
                                        .frame(minWidth: 36, alignment: .leading)
                                    Text(row.white)
                                        .chessPrimaryText()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text(row.black ?? "")
                                        .chessPrimaryText()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .font(.body.monospaced())
                                .padding(.vertical, 10)
                                .accessibilityElement(children: .combine)
                                Divider()
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .navigationTitle("Moves")
                .navigationBarTitleDisplayMode(.inline)
                .chessNavigationStyle()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showingHistory = false }
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .environment(\.colorScheme, .dark)
        }
    }

    private func summary(_ all: [Row], count: Int) -> some View {
        HStack(spacing: 12) {
            if all.count > count {
                Text("…")
                    .chessSupportingText()
            }
            ForEach(Array(all.suffix(count))) { row in
                HStack(spacing: 5) {
                    Text("\(row.number).")
                        .chessSupportingText()
                    Text(row.white)
                        .chessPrimaryText()
                    if let black = row.black {
                        Text(black)
                            .chessPrimaryText()
                    }
                }
            }
        }
        .font(.footnote.monospaced())
        .lineLimit(1)
        .fixedSize(horizontal: true, vertical: false)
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
                return "\(row.number). \(row.white) \(black)"
            }
            return "\(row.number). \(row.white)"
        }.joined(separator: ", ")
    }

    private struct Row: Identifiable {
        let number: Int
        let white: String
        let black: String?
        var id: Int { number }
    }
}
