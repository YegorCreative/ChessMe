import SwiftUI
import UIKit

@main
struct ChessMeApp: App {
    @StateObject private var academyProgress: AcademyProgressStore
    @StateObject private var preferences: AppPreferences
    @StateObject private var cloudSync: ChessCloudSync
    @StateObject private var savedGames: SavedGamesStore

    init() {
        let academyProgress = AcademyProgressStore()
        let preferences = AppPreferences()
        _academyProgress = StateObject(wrappedValue: academyProgress)
        _preferences = StateObject(wrappedValue: preferences)
        let arguments = ProcessInfo.processInfo.arguments
        var savedGames: SavedGamesStore?
        #if DEBUG
        if arguments.contains("-demo-saved") || arguments.contains("-demo-store") {
            let suite = "chessme.demo.savedGames"
            let defaults = UserDefaults(suiteName: suite) ?? .standard
            if !arguments.contains("-keep-demo") {
                defaults.removeObject(forKey: SavedGamesStore.localKey)
            }
            let isolated = SavedGamesStore(defaults: defaults)
            if !arguments.contains("-keep-demo"),
               let demo = SavedGame.demo(
                    finished: arguments.contains("-demo-finished"),
                    computer: arguments.contains("-demo-computer"),
                    timed: !arguments.contains("-demo-untimed")
               ) {
                isolated.save(demo)
            }
            savedGames = isolated
        }
        #endif
        _savedGames = StateObject(
            wrappedValue: savedGames ?? SavedGamesStore(cloud: ICloudSavedGamesStore())
        )
        _cloudSync = StateObject(
            wrappedValue: ChessCloudSync(
                progress: academyProgress,
                preferences: preferences,
                cloud: ICloudKeyValueStore()
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            ChessRoot(preferences: preferences, academyProgress: academyProgress, savedGames: savedGames)
        }
    }
}

private struct ChessRoot: View {
    private var debugTheme: String? {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-demo-saved"),
           let index = arguments.firstIndex(of: "-demo-theme"),
           index + 1 < arguments.count {
            return arguments[index + 1]
        }
        #endif
        return nil
    }

    @ObservedObject var preferences: AppPreferences
    @ObservedObject var academyProgress: AcademyProgressStore
    @ObservedObject var savedGames: SavedGamesStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        NavigationStack {
            root
        }
        .environmentObject(academyProgress)
        .environmentObject(preferences)
        .environment(\.savedGames, savedGames)
        .environment(\.pieceTheme, debugTheme.map { PieceTheme.migrated(from: $0) } ?? preferences.pieceTheme)
        .environment(\.boardTheme, debugTheme.flatMap { BoardTheme(rawValue: $0) } ?? preferences.boardTheme)
        .environment(\.chessHighContrast, preferences.highContrastBoard)
        .environment(\.showBoardCoordinates, preferences.showCoordinates)
        .environment(\.chessReduceMotion, systemReduceMotion || preferences.reduceMotion)
        .environment(\.chessTextSize, preferences.textSize)
        .dynamicTypeSize(preferences.textSize.dynamicTypeSize)
        .environment(\.legibilityWeight, preferences.boldText ? .bold : nil)
        .tint(ChessTheme.accent)
        .environment(\.chessSystemScheme, systemScheme)
        .environment(\.colorScheme, .dark)
        .background(ChessStatusBarBridge().frame(width: 0, height: 0))
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                savedGames.synchronize()
            }
        }
    }

    @ViewBuilder
    private var root: some View {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-open-resume"), let saved = savedGames.games.first {
            GameView(saved: saved)
        } else if arguments.contains("-open-table") {
            GameView(configuration: .table)
        } else if arguments.contains("-open-pass") {
            GameView(configuration: .passAndPlay)
        } else if arguments.contains("-open-two-player") {
            TwoPlayerSetupView()
        } else if arguments.contains("-open-computer") {
            ComputerPlayView()
        } else if arguments.contains("-open-academy") {
            AcademyPathwayView()
        } else if arguments.contains("-open-rook") {
            AcademyLessonView(lesson: LessonCatalog.rook)
        } else if arguments.contains("-open-appearance") {
            AppearanceSettingsView()
        } else if arguments.contains("-open-credits") {
            CreditsView()
        } else if arguments.contains("-open-clock-game") {
            GameView(configuration: {
                var configuration = PlayConfiguration.passAndPlay
                configuration.orientation = .whiteFixed
                configuration.timeControl = arguments.contains("-low-clock")
                    ? TimeControl(minutes: 0.15, increment: 2)
                    : TimeControl(minutes: 3, increment: 2)
                return configuration
            }())
        } else if arguments.contains("-open-game") {
            GameView(configuration: .passAndPlay)
        } else {
            HomeView()
        }
    }
}

/// Keeps the status bar light on the teal background without changing the
/// system appearance that the root view uses to choose the light or dark palette.
private struct ChessStatusBarBridge: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller { Controller() }
    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.applyStyle()
    }

    final class Controller: UIViewController {
        override func loadView() {
            view = UIView(frame: .zero)
            view.backgroundColor = .clear
            view.isUserInteractionEnabled = false
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            applyStyle()
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            applyStyle()
        }

        func applyStyle() {
            DispatchQueue.main.async { [weak self] in
                guard let window = self?.viewIfLoaded?.window else { return }
                for controller in Self.chain(window.rootViewController) {
                    controller.setNeedsStatusBarAppearanceUpdate()
                }
                if let root = window.rootViewController, root.overrideUserInterfaceStyle != .dark {
                    root.overrideUserInterfaceStyle = .dark
                }
            }
        }

        private static func chain(_ controller: UIViewController?) -> [UIViewController] {
            guard let controller else { return [] }
            var result = [controller]
            for child in controller.children {
                result += chain(child)
            }
            if let presented = controller.presentedViewController {
                result += chain(presented)
            }
            return result
        }
    }
}
