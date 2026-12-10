import SwiftUI
import Combine

class DisciplineManager: ObservableObject {
    private let defaults = UserDefaults.standard

    @Published var tasks: [ChecklistTask] {
        didSet {
            saveTasks()
            NotificationManager.shared.updateAllNotifications(for: tasks)
        }
    }
    @Published var goalTitle: String? {
        didSet { defaults.set(goalTitle, forKey: "goalTitle") }
    }
    @Published var goalStartDate: Date? {
        didSet { defaults.set(goalStartDate, forKey: "goalStartDate") }
    }
    @Published var goalEndDate: Date? {
        didSet { defaults.set(goalEndDate, forKey: "goalEndDate") }
    }

    init() {
        let today = Calendar.current.startOfDay(for: Date())
        if let data = defaults.data(forKey: "checklistTasks"),
           let savedTasks = try? JSONDecoder().decode([ChecklistTask].self, from: data) {
            if let lastChecklistDate = defaults.object(forKey: "lastChecklistDate") as? Date,
               !Calendar.current.isDate(lastChecklistDate, inSameDayAs: today) {
                tasks = savedTasks.compactMap { savedTask in
                    guard savedTask.frequency == .daily else { return nil }
                    var task = savedTask
                    let time = Calendar.current.dateComponents([.hour, .minute, .second], from: task.date)
                    task.date = Calendar.current.date(
                        bySettingHour: time.hour ?? 0,
                        minute: time.minute ?? 0,
                        second: time.second ?? 0,
                        of: today
                    ) ?? today
                    task.status = .ash
                    task.isRepaid = false
                    task.startTime = nil
                    return task
                }
            } else {
                tasks = savedTasks
            }
        } else {
            tasks = []
        }
        goalTitle = defaults.string(forKey: "goalTitle")
        goalStartDate = defaults.object(forKey: "goalStartDate") as? Date
        goalEndDate = defaults.object(forKey: "goalEndDate") as? Date
        defaults.set(today, forKey: "lastChecklistDate")
        saveTasks()
    }

    private func saveTasks() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        defaults.set(data, forKey: "checklistTasks")
    }

    var activeTask: ChecklistTask? {
        let sortedTasks = tasks.sorted { $0.date < $1.date }

        // 1. Ongoing (Spark)
        if let active = sortedTasks.first(where: { $0.status == .spark }) {
            return active
        }
        // 2. Next (Ash)
        if let next = sortedTasks.first(where: { $0.status == .ash && !$0.isExpired }) {
            return next
        }
        // 3. Penalty
        if let locked = sortedTasks.first(where: { $0.isExpired && $0.status != .flame && !$0.isRepaid }) {
            return locked
        }
        return nil
    }

    var currentMissionText: String {
        guard let task = activeTask else {
            let coreTasks = tasks.filter { $0.category == .core }
            if !coreTasks.isEmpty && coreTasks.allSatisfy({ $0.status == .flame || $0.isRepaid }) {
                return "ALL MISSIONS ACCOMPLISHED"
            }
            return "NO MISSION SCHEDULED"
        }

        if task.status == .spark { return "ONGOING: \(task.activity.uppercased())" }
        if task.status == .ash && !task.isExpired { return "NEXT: \(task.activity.uppercased())" }
        return "PENALTY PENDING: \(task.activity.uppercased())"
    }

    func completeTask(_ task: ChecklistTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].status = .flame
            objectWillChange.send()
        }
    }
}
