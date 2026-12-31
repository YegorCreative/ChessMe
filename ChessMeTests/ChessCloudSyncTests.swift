import Foundation
import Testing
@testable import ChessMe

@MainActor
struct ChessCloudSyncTests {
    @Test func mergeKeepsCompletedLessonsFromBothDevices() {
        let phone = sample(completed: ["rook"], step: ["bishop": "bishop-lines"], revision: 10)
        let pad = sample(completed: ["bishop"], step: ["rook": "rook-capture"], revision: 20)

        let merged = ChessCloudRecord.merge(phone, pad)

        #expect(Set(merged.completedLessonIDs) == ["rook", "bishop"])
        #expect(merged.currentStepIDs["rook"] == nil)
        #expect(merged.currentStepIDs["bishop"] == nil)
        #expect(merged.textSize == pad.textSize)
    }

    @Test func mergeKeepsTheFurtherLessonStep() {
        let earlier = sample(completed: [], step: ["rook": "rook-lines"], revision: 50)
        let further = sample(completed: [], step: ["rook": "rook-capture"], revision: 10)

        let merged = ChessCloudRecord.merge(earlier, further)

        #expect(merged.currentStepIDs["rook"] == "rook-capture")
    }

    @Test func aNewDevicePicksUpCloudProgress() {
        let cloud = MemoryCloud()
        let saved = sample(completed: ["rook", "knight"], step: ["bishop": "bishop-color"], revision: 30)
        cloud.save(saved)

        let progress = AcademyProgressStore(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let preferences = AppPreferences(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        _ = ChessCloudSync(progress: progress, preferences: preferences, cloud: cloud)

        #expect(progress.isCompleted("rook"))
        #expect(progress.isCompleted("knight"))
        #expect(progress.currentStepID(for: "bishop") == "bishop-color")
    }

    @Test func localProgressUploadsAndSurvivesASecondDevice() {
        let cloud = MemoryCloud()
        cloud.didFinishInitialSync = true
        let firstDefaults = UserDefaults(suiteName: UUID().uuidString)!
        let progress = AcademyProgressStore(defaults: firstDefaults)
        let preferences = AppPreferences(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let sync = ChessCloudSync(progress: progress, preferences: preferences, cloud: cloud)

        progress.markCompleted("queen")
        preferences.pieceTheme = .ceramic
        _ = sync

        let otherProgress = AcademyProgressStore(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let otherPreferences = AppPreferences(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        _ = ChessCloudSync(progress: otherProgress, preferences: otherPreferences, cloud: cloud)

        #expect(otherProgress.isCompleted("queen"))
        #expect(otherPreferences.pieceTheme == .ceramic)
        #expect(otherPreferences.boardTheme == .ceramic)
    }

    @Test func legacyCloudPieceThemeMigratesToClassic() {
        let cloud = MemoryCloud()
        var saved = sample(completed: [], step: [:], revision: 40)
        saved.pieceTheme = "royal"
        saved.boardTheme = nil
        cloud.save(saved)

        let progress = AcademyProgressStore(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        let preferences = AppPreferences(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        _ = ChessCloudSync(progress: progress, preferences: preferences, cloud: cloud)

        #expect(preferences.pieceTheme == .classic)
        #expect(preferences.boardTheme == .classic)
    }

    private func sample(
        completed: [String],
        step: [String: String],
        revision: TimeInterval
    ) -> ChessCloudRecord {
        ChessCloudRecord(
            startedLessonIDs: completed + Array(step.keys),
            completedLessonIDs: completed,
            currentStepIDs: step,
            textSize: "medium",
            boldText: false,
            highContrastBoard: false,
            showCoordinates: true,
            hapticsEnabled: true,
            reduceMotion: false,
            pieceTheme: "classic",
            boardTheme: "classic",
            revision: revision
        )
    }
}

@MainActor
private final class MemoryCloud: ChessCloudStoring {
    var didFinishInitialSync = false
    var onRemoteChange: (() -> Void)?
    private var record: ChessCloudRecord?

    func load() -> ChessCloudRecord? {
        record
    }

    func save(_ record: ChessCloudRecord) {
        self.record = record
    }
}
