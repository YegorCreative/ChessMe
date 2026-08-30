import Foundation
import Testing
@testable import ChessMe

@MainActor
struct AcademyProgressTests {
    @Test func progressSurvivesAFreshStore() {
        let suite = "academy.progress.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!

        let first = AcademyProgressStore(defaults: defaults)
        first.markStarted("rook")
        first.setCurrentStep("rook-block", lessonID: "rook")
        first.markCompleted("bishop")

        let restored = AcademyProgressStore(defaults: defaults)
        #expect(restored.isStarted("rook"))
        #expect(restored.currentStepID(for: "rook") == "rook-block")
        #expect(restored.isCompleted("bishop"))
        #expect(restored.completedCount == 1)
    }

    @Test func completedLessonClearsTheCurrentStep() {
        let defaults = UserDefaults(suiteName: "academy.progress.\(UUID().uuidString)")!
        let store = AcademyProgressStore(defaults: defaults)
        store.setCurrentStep("rook-lines", lessonID: "rook")
        store.markCompleted("rook")

        #expect(store.isCompleted("rook"))
        #expect(store.currentStepID(for: "rook") == nil)
        #expect(store.restoredStepIndex(for: LessonCatalog.rook) == 0)
    }

    @Test func inProgressLessonResumesTheStoredStep() {
        let defaults = UserDefaults(suiteName: "academy.progress.\(UUID().uuidString)")!
        let store = AcademyProgressStore(defaults: defaults)
        store.setCurrentStep("rook-capture", lessonID: "rook")

        #expect(store.restoredStepIndex(for: LessonCatalog.rook) == 3)
    }

    @Test func pathwayCompletionCountsAuthoredWinsAgainstTheFullPath() {
        let defaults = UserDefaults(suiteName: "academy.progress.\(UUID().uuidString)")!
        let store = AcademyProgressStore(defaults: defaults)
        store.markCompleted("rook")
        store.markCompleted("bishop")

        let completion = store.pathwayCompletion(in: LessonCatalog.learnThePieces)
        #expect(completion.completed == 2)
        #expect(completion.total == 12)
    }
}
