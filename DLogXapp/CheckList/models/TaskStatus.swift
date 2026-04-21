import SwiftUI

enum TaskStatus {
    case ash, spark, flame ,locked
    
    var color: Color {
        switch self {
        case .ash: return Color.gray.opacity(0.3)
        case .spark: return .white
        case .flame: return .orange
        case .locked: return Color.red.opacity(0.2)
        }
    }
    
    var textColor: Color {
        switch self {
        case .ash: return .white.opacity(0.5)
        case .spark: return .black
        case .flame: return .black
        case .locked: return Color.red.opacity(0.2)
        }
    }
}
enum TaskType: String, CaseIterable {
    case instant = "Instant"
    case session = "Session"
}
enum TaskFrequency: String, CaseIterable {
    case today = "Just Today"
    case daily = "Daily Routine"
}
enum TaskCategory: String, CaseIterable {
    case core = "Core Discipline"
    case addon = "Add-on"
}
struct ChecklistTask: Identifiable, Equatable {
    let id = UUID()
    var date: Date
    var activity: String
    var type: TaskType
    var frequency: TaskFrequency = .daily
    var category: TaskCategory = .core
    var status: TaskStatus = .ash
    var startTime: Date? = nil
    var isRepaid: Bool = false
    var scheduledStartTime: Date? {
            return date
        }
        
        var expirationTime: Date? {
            let expirationLimit: TimeInterval = 2 * 60 * 60
            return date.addingTimeInterval(expirationLimit)
        }
    var duration: TimeInterval? = nil
    var repaymentOptions: [String] = ["10 Burpees", "Read 5 Pages", "No Sugar for rest Day"]
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        return formatter.string(from: date)
    }
    var isExpired: Bool {
        let expirationLimit: TimeInterval = 2 * 60 * 60
        return Date() > date.addingTimeInterval(expirationLimit) && status != .flame && !isRepaid
    }
}
