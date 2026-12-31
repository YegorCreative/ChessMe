import Foundation
import Combine

final class AcademyProgressStore: ObservableObject {
    @Published private(set) var startedIDs: Set<String>
    @Published private(set) var completedIDs: Set<String>
    @Published private(set) var currentStepIDs: [String: String]

    var onLocalChange: (() -> Void)?

    private let defaults: UserDefaults
    private let startedKey = "chessme.academy.started"
    private let completedKey = "chessme.academy.completed"
    private let currentStepKey = "chessme.academy.currentStep"
    private var isApplyingCloud = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        startedIDs = Set(defaults.stringArray(forKey: startedKey) ?? [])
        completedIDs = Set(defaults.stringArray(forKey: completedKey) ?? [])
        currentStepIDs = defaults.dictionary(forKey: currentStepKey) as? [String: String] ?? [:]
    }

    func markStarted(_ lessonID: String) {
        startedIDs.insert(lessonID)
        persist()
    }

    func setCurrentStep(_ stepID: String, lessonID: String) {
        startedIDs.insert(lessonID)
        currentStepIDs[lessonID] = stepID
        persist()
    }

    func markCompleted(_ lessonID: String) {
        startedIDs.insert(lessonID)
        completedIDs.insert(lessonID)
        currentStepIDs[lessonID] = nil
        persist()
    }

    func isStarted(_ lessonID: String) -> Bool {
        startedIDs.contains(lessonID)
    }

    func isCompleted(_ lessonID: String) -> Bool {
        completedIDs.contains(lessonID)
    }

    func currentStepID(for lessonID: String) -> String? {
        currentStepIDs[lessonID]
    }

    func restoredStepIndex(for lesson: ChessLesson) -> Int {
        guard !isCompleted(lesson.id),
              let stepID = currentStepIDs[lesson.id],
              let index = lesson.steps.firstIndex(where: { $0.id == stepID })
        else {
            return 0
        }
        return index
    }

    var completedCount: Int {
        completedIDs.count
    }

    func pathwayCompletion(in pathway: AcademyPathway) -> (completed: Int, total: Int) {
        let authored = pathway.authoredLessons.map(\.id)
        let done = authored.filter(completedIDs.contains).count
        return (done, pathway.lessons.count)
    }

    func applyCloud(started: Set<String>, completed: Set<String>, currentSteps: [String: String]) {
        isApplyingCloud = true
        startedIDs = started
        completedIDs = completed
        currentStepIDs = currentSteps
        writeLocal()
        isApplyingCloud = false
    }

    private func persist() {
        writeLocal()
        guard !isApplyingCloud else {
            return
        }
        onLocalChange?()
    }

    private func writeLocal() {
        defaults.set(Array(startedIDs), forKey: startedKey)
        defaults.set(Array(completedIDs), forKey: completedKey)
        defaults.set(currentStepIDs, forKey: currentStepKey)
    }
}
