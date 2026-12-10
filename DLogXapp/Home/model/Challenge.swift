//
//  Challenge.swift
//  DLogXapp
//

import Foundation
import SwiftData

@available(iOS 17.0, *)
@Model
final class Challenge: Identifiable {
    var id: UUID = UUID()
    var title: String = "120 Days Discipline"
    var startDate: Date = Calendar.current.startOfDay(for: Date())
    var endDate: Date = Calendar.current.date(
        byAdding: .day,
        value: 119,
        to: Calendar.current.startOfDay(for: Date())
    ) ?? Date()
    var totalDays: Int = 120
    var isCompleted: Bool = false
    var completedAt: Date?
    var masterRoutineData: Data? // swiftlint:disable:this inclusive_language

    @Relationship(deleteRule: .cascade, inverse: \DailyLog.challenge)
    var logs: [DailyLog] = []

    var masterRoutine: [ChecklistTask] { // swiftlint:disable:this inclusive_language
        get {
            guard let data = masterRoutineData else { return ChecklistData.todayTasks() }
            return (try? JSONDecoder().decode([ChecklistTask].self, from: data)) ?? ChecklistData.todayTasks()
        }
        set {
            masterRoutineData = try? JSONEncoder().encode(newValue)
        }
    }

    init(
        id: UUID = UUID(),
        title: String = "120 Days Discipline",
        startDate: Date = Calendar.current.startOfDay(for: Date()),
        endDate: Date = Calendar.current.date(
            byAdding: .day,
            value: 119,
            to: Calendar.current.startOfDay(for: Date())
        ) ?? Date(),
        totalDays: Int = 120,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        masterRoutine: [ChecklistTask] = ChecklistData.todayTasks() // swiftlint:disable:this inclusive_language
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.totalDays = totalDays
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.masterRoutineData = try? JSONEncoder().encode(masterRoutine)
    }
}
