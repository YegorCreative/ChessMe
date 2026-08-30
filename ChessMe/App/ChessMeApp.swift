import SwiftUI

@main
struct ChessMeApp: App {
    @StateObject private var academyProgress = AcademyProgressStore()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                root
            }
            .environmentObject(academyProgress)
            .tint(.primary)
        }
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
