import SwiftUI

struct ContinueGamesView: View {
    @ObservedObject var store: SavedGamesStore
    @Environment(\.compactHomeCards) private var compact

    var body: some View {
        let games = store.activeGames.filter { $0.restoredGame() != nil }
        if let latest = games.first {
            VStack(alignment: .leading, spacing: 10) {
                NavigationLink {
                    GameView(saved: latest)
                } label: {
                    HStack(spacing: compact ? 10 : 14) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: compact ? 38 : 48, height: compact ? 38 : 48)
                            .background(
                                LinearGradient(
                                    colors: [Color(chessHex: 0x0B9294), Color(chessHex: 0x035B68)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                            )
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Continue game")
                                .font(.system(compact ? .headline : .title3, design: .rounded, weight: .heavy))
                                .foregroundStyle(Color(chessHex: 0x033D47))
                            .fixedSize(horizontal: false, vertical: true)
                            Text(latest.summary)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color(chessHex: 0x285B61))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 4)
                        if compact {
                            Image(systemName: "chevron.right")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color(chessHex: 0x035B68))
                                .accessibilityHidden(true)
                        } else {
                            Text("Resume")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color(chessHex: 0x035B68))
                                .fixedSize()
                        }
                    }
                    .padding(compact ? 10 : 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(
                            colors: [.white, Color(chessHex: 0xDDF8F3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(.white.opacity(0.9), lineWidth: 1)
                    }
                    .shadow(color: Color(chessHex: 0x01242C).opacity(0.32), radius: 16, y: 8)
                }
                .buttonStyle(ChessPressButtonStyle())
                .accessibilityElement(children: .combine)

                if games.count > 1 {
                    Menu {
                        ForEach(Array(games.dropFirst()), id: \.id) { game in
                            Button {
                                selected = game
                            } label: {
                                Text(game.summary)
                            }
                        }
                    } label: {
                        Label("Other saved games (\(games.count - 1))", systemImage: "clock.arrow.circlepath")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(minHeight: 32)
                    }
                }
            }
            .navigationDestination(item: $selectedRoute) { route in
                GameView(saved: route.game)
            }
        }
    }

    @State private var selectedRoute: Route?

    private struct Route: Hashable {
        let game: SavedGame
        static func == (lhs: Self, rhs: Self) -> Bool { lhs.game.id == rhs.game.id }
        func hash(into hasher: inout Hasher) { hasher.combine(game.id) }
    }

    private var selected: SavedGame? {
        get { selectedRoute?.game }
        nonmutating set { selectedRoute = newValue.map { Route(game: $0) } }
    }
}
