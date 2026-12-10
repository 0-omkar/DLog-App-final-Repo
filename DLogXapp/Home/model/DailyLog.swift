//
//  DailyLog.swift
//  DLogXapp
//

import Foundation
import SwiftData

@available(iOS 17.0, *)
@Model
final class DailyLog: Identifiable {
    var id: UUID = UUID()
    var date: Date
    var state: DayState
    var dayNumber: Int
    var photoFileName: String?
    var learningNote: String?
    var totalDurationSeconds: TimeInterval = 0
    var tasksData: Data?

    var challenge: Challenge?

    var tasks: [ChecklistTask] {
        get {
            guard let data = tasksData else { return [] }
            return (try? JSONDecoder().decode([ChecklistTask].self, from: data)) ?? []
        }
        set {
            tasksData = try? JSONEncoder().encode(newValue)
        }
    }

    init(
        id: UUID = UUID(),
        date: Date,
        state: DayState,
        dayNumber: Int,
        photoFileName: String? = nil,
        learningNote: String? = nil,
        totalDurationSeconds: TimeInterval = 0,
        tasks: [ChecklistTask] = []
    ) {
        self.id = id
        self.date = date
        self.state = state
        self.dayNumber = dayNumber
        self.photoFileName = photoFileName
        self.learningNote = learningNote
        self.totalDurationSeconds = totalDurationSeconds
        self.tasksData = try? JSONEncoder().encode(tasks)
    }
}
