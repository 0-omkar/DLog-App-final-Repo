//
//  ChallengeService.swift
//  DLogXapp
//
//  Created for D-Log App Store Launch.
//

import Foundation
import SwiftData

@available(iOS 17.0, *)
@MainActor
struct ChallengeService {

    /// Returns the currently active (incomplete) challenge, if any.
    static func getActiveChallenge(in context: ModelContext) -> Challenge? {
        var descriptor = FetchDescriptor<Challenge>(
            predicate: #Predicate<Challenge> { !$0.isCompleted },
            sortBy: [SortDescriptor(\Challenge.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    /// Retrieves or seeds the active challenge with a full 120-day grid of DailyLogs.
    static func getOrCreateActiveChallenge(
        in context: ModelContext,
        defaultTitle: String = "7 Days Discipline",
        startDate: Date = Calendar.current.startOfDay(for: Date()),
        endDate: Date? = nil,
        masterRoutine: [ChecklistTask] = [] // swiftlint:disable:this inclusive_language
    ) -> Challenge {
        if let existing = getActiveChallenge(in: context) {
            // Ensure logs exist
            if existing.logs.isEmpty {
                populateLogs(for: existing, in: context, masterRoutine: masterRoutine)
            }
            return existing
        }

        let start = Calendar.current.startOfDay(for: startDate)
        let end = endDate ?? (Calendar.current.date(byAdding: .day, value: 6, to: start) ?? start)
        let calendar = Calendar.current
        let daysBetween = calendar.dateComponents([.day], from: start, to: end).day ?? 6
        let totalDays = max(1, daysBetween + 1)

        let newChallenge = Challenge(
            title: defaultTitle,
            startDate: start,
            endDate: end,
            totalDays: totalDays,
            isCompleted: false,
            masterRoutine: masterRoutine
        )
        context.insert(newChallenge)
        populateLogs(for: newChallenge, in: context, masterRoutine: masterRoutine)
        try? context.save()
        return newChallenge
    }

    /// Populates daily logs for a given challenge, protecting past logs.
    static func populateLogs(
        for challenge: Challenge,
        in context: ModelContext,
        masterRoutine: [ChecklistTask] // swiftlint:disable:this inclusive_language
    ) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: challenge.startDate)
        let totalDays = challenge.totalDays

        for dayIndex in 0..<totalDays {
            guard let dayDate = calendar.date(byAdding: .day, value: dayIndex, to: start) else { continue }
            let dayNum = dayIndex + 1

            // Check if log already exists
            if !challenge.logs.contains(where: { $0.dayNumber == dayNum }) {
                let isToday = calendar.isDateInToday(dayDate)
                let initialDayState: DayState = isToday ? .spark : .ash
                let initialTasks: [ChecklistTask] = isToday ? masterRoutine : []

                let log = DailyLog(
                    date: dayDate,
                    state: initialDayState,
                    dayNumber: dayNum,
                    tasks: initialTasks
                )
                log.challenge = challenge
                context.insert(log)
                challenge.logs.append(log)
            }
        }
    }

    /// Finds today's log within the active challenge, ensuring today's tasks are populated.
    static func getTodayLog(
        for challenge: Challenge,
        in context: ModelContext,
        masterRoutine: [ChecklistTask] // swiftlint:disable:this inclusive_language
    ) -> DailyLog? {
        let calendar = Calendar.current
        if let existingToday = challenge.logs.first(where: { calendar.isDateInToday($0.date) }) {
            if existingToday.tasks.isEmpty && !masterRoutine.isEmpty {
                existingToday.tasks = masterRoutine
                try? context.save()
            }
            return existingToday
        }
        return nil
    }

    /// Evaluates if the challenge is ready for the ascension ceremony:
    /// On the final day: either all checklist tasks are completed, or the clock reaches 12:00 PM (noon).
    static func isChallengeComplete(challenge: Challenge) -> Bool {
        guard !challenge.isCompleted else { return false }

        let now = Date()
        let calendar = Calendar.current
        let startOfNow = calendar.startOfDay(for: now)
        let startOfEnd = calendar.startOfDay(for: challenge.endDate)

        // If we have progressed past the challenge end date
        if startOfNow > startOfEnd {
            return true
        }

        // If today is the last day
        let isLastDay = calendar.isDate(now, inSameDayAs: challenge.endDate)
        if isLastDay {
            let todayLog = challenge.logs.first(where: { calendar.isDateInToday($0.date) })

            // Condition 1: All tasks for the final day are complete
            if let log = todayLog, !log.tasks.isEmpty {
                let coreTasks = log.tasks.filter { $0.category == .core }
                let coreCompleted = !coreTasks.isEmpty && coreTasks.allSatisfy { $0.status == .flame || $0.isRepaid }
                if coreCompleted {
                    return true
                }
            }

            // Condition 2: It is 12:00 PM (noon) or later on the last day
            let hour = calendar.component(.hour, from: now)
            if hour >= 12 {
                return true
            }
        }

        return false
    }

    /// Archives the current completed challenge and initializes a fresh challenge.
    @discardableResult
    static func completeCurrentAndStartNew(
        current: Challenge,
        newTitle: String? = nil,
        durationDays: Int = 120,
        in context: ModelContext,
        disciplineManager: DisciplineManager
    ) -> Challenge {
        // 1. Seal and archive the current challenge
        current.isCompleted = true
        current.completedAt = Date()

        // 2. Prepare master routine for the new challenge (reset states to .ash)
        let freshRoutine = disciplineManager.tasks.map { task -> ChecklistTask in
            var freshTask = task
            freshTask.status = .ash
            freshTask.isRepaid = false
            freshTask.startTime = nil
            return freshTask
        }
        disciplineManager.tasks = freshRoutine

        // 3. Create fresh challenge
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.date(byAdding: .day, value: durationDays - 1, to: start) ?? start
        let nextTitle = newTitle ?? current.title

        disciplineManager.goalTitle = nextTitle
        disciplineManager.goalStartDate = start
        disciplineManager.goalEndDate = end

        let newChallenge = Challenge(
            title: nextTitle,
            startDate: start,
            endDate: end,
            totalDays: durationDays,
            isCompleted: false,
            masterRoutine: freshRoutine
        )
        context.insert(newChallenge)
        populateLogs(for: newChallenge, in: context, masterRoutine: freshRoutine)

        try? context.save()
        return newChallenge
    }

    /// Updates the active challenge's title, timeline dates, and daily logs in SwiftData.
    static func updateActiveChallenge( // swiftlint:disable:this function_parameter_count
        challenge: Challenge,
        newTitle: String,
        newStartDate: Date,
        newEndDate: Date,
        in context: ModelContext,
        disciplineManager: DisciplineManager
    ) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: newStartDate)
        let end = calendar.startOfDay(for: newEndDate)
        let daysBetween = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        let newTotalDays = max(1, daysBetween + 1)

        // 1. Update Challenge properties
        challenge.title = newTitle
        challenge.startDate = start
        challenge.endDate = end
        challenge.totalDays = newTotalDays

        // 2. Synchronize with DisciplineManager
        disciplineManager.goalTitle = newTitle
        disciplineManager.goalStartDate = start
        disciplineManager.goalEndDate = end

        // 3. Re-align daily logs
        let existingLogs = challenge.logs.sorted(by: { $0.dayNumber < $1.dayNumber })
        var updatedLogs: [DailyLog] = []

        for dayIndex in 0..<newTotalDays {
            guard let targetDate = calendar.date(byAdding: .day, value: dayIndex, to: start) else { continue }
            let dayNum = dayIndex + 1
            let isToday = calendar.isDateInToday(targetDate)

            if dayIndex < existingLogs.count {
                // Re-use existing log, update its date and dayNumber
                let log = existingLogs[dayIndex]
                log.date = targetDate
                log.dayNumber = dayNum
                if isToday && log.tasks.isEmpty {
                    log.tasks = challenge.masterRoutine
                }
                updatedLogs.append(log)
            } else {
                // Create new log if timeline was extended
                let initialDayState: DayState = isToday ? .spark : .ash
                let newLog = DailyLog(
                    date: targetDate,
                    state: initialDayState,
                    dayNumber: dayNum,
                    tasks: isToday ? challenge.masterRoutine : []
                )
                newLog.challenge = challenge
                context.insert(newLog)
                updatedLogs.append(newLog)
            }
        }

        // Delete any excess logs if timeline was shortened
        if existingLogs.count > newTotalDays {
            for excessIndex in newTotalDays..<existingLogs.count {
                context.delete(existingLogs[excessIndex])
            }
        }

        challenge.logs = updatedLogs
        try? context.save()
    }
}
