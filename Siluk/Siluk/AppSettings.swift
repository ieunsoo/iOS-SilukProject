import SwiftUI
import Observation

// MARK: - AppSettings
@MainActor
@Observable
class AppSettings {
    static let shared = AppSettings()

    static let minRepeatGoal = 1
    static let maxRepeatGoal = 10

    var showGuideImage: Bool {
        didSet { defaults.set(showGuideImage, forKey: "showGuideImage") }
    }
    var guideImageScale: Double {
        didSet { defaults.set(guideImageScale, forKey: "guideImageScale") }
    }
    var useWhiteImage: Bool {
        didSet { defaults.set(useWhiteImage, forKey: "useWhiteImage") }
    }
    var faceDetectionSensitivity: Double {
        didSet { defaults.set(faceDetectionSensitivity, forKey: "faceDetectionSensitivity") }
    }
    var routineRepeatGoal: Int {
        didSet { defaults.set(routineRepeatGoal, forKey: "routineRepeatGoal") }
    }
    var selectedActionIDs: [String] {
        didSet { defaults.set(selectedActionIDs, forKey: "selectedActionIDs") }
    }

    var configuredRoutine: [FaceAction] {
        let selectedSet = Set(selectedActionIDs)
        return FaceAction.defaultRoutine
            .filter { selectedSet.contains($0.id) }
            .map { $0.withRepeatGoal(routineRepeatGoal) }
    }

    @ObservationIgnored private let defaults = UserDefaults.standard

    private init() {
        let allActionIDs = FaceAction.defaultRoutine.map(\.id)

        defaults.register(defaults: [
            "showGuideImage": true,
            "guideImageScale": 1.0,
            "useWhiteImage": false,
            "faceDetectionSensitivity": 0.5,
            "routineRepeatGoal": 5,
        ])

        showGuideImage = defaults.bool(forKey: "showGuideImage")
        guideImageScale = defaults.double(forKey: "guideImageScale")
        useWhiteImage = defaults.bool(forKey: "useWhiteImage")
        faceDetectionSensitivity = defaults.double(forKey: "faceDetectionSensitivity")

        let storedRepeatGoal = defaults.integer(forKey: "routineRepeatGoal")
        routineRepeatGoal = min(max(storedRepeatGoal == 0 ? 5 : storedRepeatGoal, Self.minRepeatGoal), Self.maxRepeatGoal)

        let validIDSet = Set(allActionIDs)
        if let savedIDs = defaults.stringArray(forKey: "selectedActionIDs") {
            let filtered = savedIDs.filter { validIDSet.contains($0) }
            selectedActionIDs = filtered.isEmpty ? allActionIDs : filtered
        } else {
            selectedActionIDs = allActionIDs
        }
    }
}
