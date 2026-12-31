import SwiftUI

@main
struct ChessMeApp: App {
    @StateObject private var academyProgress: AcademyProgressStore
    @StateObject private var preferences: AppPreferences
    @StateObject private var cloudSync: ChessCloudSync

    init() {
        let academyProgress = AcademyProgressStore()
        let preferences = AppPreferences()
        _academyProgress = StateObject(wrappedValue: academyProgress)
        _preferences = StateObject(wrappedValue: preferences)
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
            ChessRoot(preferences: preferences, academyProgress: academyProgress)
        }
    }
}

private struct ChessRoot: View {
    @ObservedObject var preferences: AppPreferences
    @ObservedObject var academyProgress: AcademyProgressStore
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        NavigationStack {
            root
        }
        .environmentObject(academyProgress)
        .environmentObject(preferences)
        .environment(\.pieceTheme, preferences.pieceTheme)
        .environment(\.chessHighContrast, preferences.highContrastBoard)
        .environment(\.showBoardCoordinates, preferences.showCoordinates)
        .environment(\.chessReduceMotion, systemReduceMotion || preferences.reduceMotion)
        .environment(\.chessTextSize, preferences.textSize)
        .dynamicTypeSize(preferences.textSize.dynamicTypeSize)
        .environment(\.legibilityWeight, preferences.boldText ? .bold : nil)
        .tint(ChessTheme.accent)
    }

    @ViewBuilder
    private var root: some View {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-open-table") {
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
        } else if arguments.contains("-open-game") {
            GameView(configuration: .passAndPlay)
        } else {
            HomeView()
        }
    }
}
