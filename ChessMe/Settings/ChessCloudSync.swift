import Combine
import Foundation

struct ChessCloudRecord: Codable, Equatable {
    var startedLessonIDs: [String]
    var completedLessonIDs: [String]
    var currentStepIDs: [String: String]
    var textSize: String
    var boldText: Bool
    var highContrastBoard: Bool
    var showCoordinates: Bool
    var hapticsEnabled: Bool
    var reduceMotion: Bool
    var pieceTheme: String
    var boardTheme: String? = nil
    var revision: TimeInterval

    /// Keeps every finished lesson from either device. Settings come from the newer copy.
    static func merge(_ local: ChessCloudRecord, _ remote: ChessCloudRecord) -> ChessCloudRecord {
        let remoteIsNewer = remote.revision > local.revision
        var result = remoteIsNewer ? remote : local
        result.startedLessonIDs = Array(Set(local.startedLessonIDs).union(remote.startedLessonIDs)).sorted()
        result.completedLessonIDs = Array(Set(local.completedLessonIDs).union(remote.completedLessonIDs)).sorted()

        let lessonIDs = Set(local.currentStepIDs.keys).union(remote.currentStepIDs.keys)
        var steps: [String: String] = [:]
        for lessonID in lessonIDs {
            if let step = preferredStep(
                lessonID: lessonID,
                local: local.currentStepIDs[lessonID],
                remote: remote.currentStepIDs[lessonID],
                remoteIsNewer: remoteIsNewer
            ) {
                steps[lessonID] = step
            }
        }
        for lessonID in result.completedLessonIDs {
            steps[lessonID] = nil
        }
        result.currentStepIDs = steps
        result.revision = max(local.revision, remote.revision)
        return result
    }

    private static func preferredStep(
        lessonID: String,
        local: String?,
        remote: String?,
        remoteIsNewer: Bool
    ) -> String? {
        switch (local, remote) {
        case (nil, nil):
            return nil
        case (let step?, nil), (nil, let step?):
            return step
        case (let localStep?, let remoteStep?):
            guard let lesson = LessonCatalog.lesson(id: lessonID) else {
                return remoteIsNewer ? remoteStep : localStep
            }
            let localIndex = lesson.steps.firstIndex { $0.id == localStep }
            let remoteIndex = lesson.steps.firstIndex { $0.id == remoteStep }
            switch (localIndex, remoteIndex) {
            case (let localIndex?, let remoteIndex?):
                return remoteIndex > localIndex ? remoteStep : localStep
            case (_, nil):
                return localStep
            case (nil, _):
                return remoteStep
            }
        }
    }
}

protocol ChessCloudStoring: AnyObject {
    func load() -> ChessCloudRecord?
    func save(_ record: ChessCloudRecord)
    var didFinishInitialSync: Bool { get }
    var onRemoteChange: (() -> Void)? { get set }
}

final class ICloudKeyValueStore: ChessCloudStoring {
    var onRemoteChange: (() -> Void)?
    private(set) var didFinishInitialSync = false

    private let store = NSUbiquitousKeyValueStore.default
    private let key = "chessme.record"
    private nonisolated(unsafe) var observer: NSObjectProtocol?

    init() {
        observer = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: store,
            queue: .main
        ) { [weak self] notification in
            let reason = notification.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int
            let finishedInitialSync = reason == NSUbiquitousKeyValueStoreInitialSyncChange
            MainActor.assumeIsolated {
                if finishedInitialSync {
                    self?.didFinishInitialSync = true
                }
                self?.onRemoteChange?()
            }
        }
        store.synchronize()
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func load() -> ChessCloudRecord? {
        guard let data = store.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(ChessCloudRecord.self, from: data)
    }

    func save(_ record: ChessCloudRecord) {
        guard let data = try? JSONEncoder().encode(record) else {
            return
        }
        store.set(data, forKey: key)
        store.synchronize()
    }
}

final class ChessCloudSync: ObservableObject {
    private let progress: AcademyProgressStore
    private let preferences: AppPreferences
    private let cloud: ChessCloudStoring
    private var isApplyingRemote = false

    init(progress: AcademyProgressStore, preferences: AppPreferences, cloud: ChessCloudStoring) {
        self.progress = progress
        self.preferences = preferences
        self.cloud = cloud

        progress.onLocalChange = { [weak self] in
            self?.push()
        }
        preferences.onLocalChange = { [weak self] in
            self?.push()
        }
        cloud.onRemoteChange = { [weak self] in
            self?.pullFromCloud()
        }
        if cloud.load() != nil {
            pullFromCloud()
        }
    }

    private func pullFromCloud() {
        guard let remote = cloud.load() else {
            if cloud.didFinishInitialSync {
                push()
            }
            return
        }
        let merged = ChessCloudRecord.merge(snapshot(), remote)
        apply(merged)
        if content(merged) != content(remote) {
            var published = merged
            published.revision = Date().timeIntervalSince1970
            cloud.save(published)
        }
    }

    private func push() {
        guard !isApplyingRemote else {
            return
        }
        var record = snapshot()
        record.revision = Date().timeIntervalSince1970
        if let remote = cloud.load() {
            record = ChessCloudRecord.merge(record, remote)
            apply(record)
        }
        cloud.save(record)
    }

    private func content(_ record: ChessCloudRecord) -> ChessCloudRecord {
        var copy = record
        copy.revision = 0
        return copy
    }

    private func snapshot() -> ChessCloudRecord {
        ChessCloudRecord(
            startedLessonIDs: progress.startedIDs.sorted(),
            completedLessonIDs: progress.completedIDs.sorted(),
            currentStepIDs: progress.currentStepIDs,
            textSize: preferences.textSize.rawValue,
            boldText: preferences.boldText,
            highContrastBoard: preferences.highContrastBoard,
            showCoordinates: preferences.showCoordinates,
            hapticsEnabled: preferences.hapticsEnabled,
            reduceMotion: preferences.reduceMotion,
            pieceTheme: preferences.pieceTheme.rawValue,
            boardTheme: preferences.boardTheme.rawValue,
            revision: 0
        )
    }

    private func apply(_ record: ChessCloudRecord) {
        isApplyingRemote = true
        progress.applyCloud(
            started: Set(record.startedLessonIDs),
            completed: Set(record.completedLessonIDs),
            currentSteps: record.currentStepIDs
        )
        preferences.applyCloud(record)
        isApplyingRemote = false
    }
}
