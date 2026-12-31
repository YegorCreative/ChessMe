import SwiftUI

struct MoveRecordView: View {
    let moves: [PlayedMove]
    var selectedPly: Int? = nil
    var onSelect: ((Int) -> Void)? = nil
    var iconOnly = false
    @State private var showingHistory = false

    var body: some View {
        let all = rows
        Button {
            if !moves.isEmpty { showingHistory = true }
        } label: {
            Group {
                if iconOnly {
                    Image(systemName: "list.number")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 32)
                } else if all.isEmpty {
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
            .padding(.horizontal, iconOnly ? 0 : 12)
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
                            if onSelect != nil {
                                PlaybackMoveButton(text: "Start position", ply: 1, selected: selectedPly == 0,
                                                   height: 44, onSelect: { _ in select(0) })
                                    .font(.body)
                                Divider()
                            }
                            ForEach(all) { row in
                                HStack(spacing: 12) {
                                    Text(String(row.number) + ".")
                                        .chessSupportingText()
                                        .frame(minWidth: 36, alignment: .leading)
                                    PlaybackMoveButton(text: row.white, ply: row.whitePly,
                                                       selected: selectedPly == row.whitePly, height: 44,
                                                       onSelect: onSelect == nil ? nil : { select($0) })
                                    PlaybackMoveButton(text: row.black ?? "", ply: row.blackPly,
                                                       selected: selectedPly == row.blackPly, height: 44,
                                                       onSelect: onSelect == nil ? nil : { select($0) })
                                }
                                .font(.body.monospaced())
                                .padding(.vertical, 2)
                                .accessibilityElement(children: .contain)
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

    private func select(_ ply: Int) {
        onSelect?(ply)
        showingHistory = false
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
            built.append(Row(number: 1, white: "…", black: moves[0].san, whitePly: 0, blackPly: 1))
            index = 1
        }
        while index < moves.count {
            let white = moves[index].san
            let black = index + 1 < moves.count ? moves[index + 1].san : nil
            built.append(Row(number: built.count + 1, white: white, black: black,
                             whitePly: index + 1, blackPly: black == nil ? 0 : index + 2))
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
        let whitePly: Int
        let blackPly: Int
        var id: Int { number }
    }
}
