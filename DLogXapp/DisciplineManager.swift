import SwiftUI
import Combine

class DisciplineManager: ObservableObject {
    @Published var tasks: [ChecklistTask] = ChecklistData.todayTasks()
    @Published var goalTitle: String? = nil
    @Published var goalStartDate: Date? = nil
    @Published var goalEndDate: Date? = nil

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
