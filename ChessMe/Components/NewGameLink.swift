import SwiftUI

struct NewGameLink<LabelContent: View>: View {
    let configuration: PlayConfiguration
    @ViewBuilder var label: () -> LabelContent

    @Environment(\.savedGames) private var savedGames

    var body: some View {
        if let savedGames {
            ObservedNewGameLink(configuration: configuration, store: savedGames, label: label)
        } else {
            NavigationLink {
                GameView(configuration: configuration)
            } label: {
                label()
            }
        }
    }
}

private struct ObservedNewGameLink<LabelContent: View>: View {
    let configuration: PlayConfiguration
    @ObservedObject var store: SavedGamesStore
    @ViewBuilder var label: () -> LabelContent

    @State private var confirming = false
    @State private var navigate = false
    @State private var resumeSaved: SavedGameRoute?

    var body: some View {
        Button {
            if store.latestActive != nil {
                confirming = true
            } else {
                navigate = true
            }
        } label: {
            label()
        }
        .confirmationDialog(
            "Start a new game?",
            isPresented: $confirming,
            titleVisibility: .visible
        ) {
            if let saved = store.latestActive, saved.restoredGame() != nil {
                Button("Resume Saved Game") {
                    resumeSaved = SavedGameRoute(saved: saved)
                }
            }
            Button("Start New Game") {
                navigate = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You have a game in progress. It will stay saved in your recent games.")
        }
        .navigationDestination(isPresented: $navigate) {
            GameView(configuration: configuration)
        }
        .navigationDestination(item: $resumeSaved) { route in
            GameView(saved: route.saved)
        }
    }
}


private struct SavedGameRoute: Hashable {
    let saved: SavedGame
    static func == (lhs: Self, rhs: Self) -> Bool { lhs.saved.id == rhs.saved.id }
    func hash(into hasher: inout Hasher) { hasher.combine(saved.id) }
}
