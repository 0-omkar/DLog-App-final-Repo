import Foundation
@preconcurrency import UserNotifications // Fixes the first warning

final class NotificationManager: Sendable {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    func updateAllNotifications(for tasks: [ChecklistTask]) {
        // Fix: Use UNUserNotificationCenter.current() directly inside the closure

        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let lifecycleIDs = requests
                .map { $0.identifier }
                .filter { $0.contains("-5minWarning") || $0.contains("-reminder-") }
            
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: lifecycleIDs)
            self.scheduleLifecycleNotifications(for: tasks)
        }
    }
    
    // MARK: - Session Timer Notification
    
    func scheduleSessionTimer(for task: ChecklistTask) {
        guard let duration = task.duration, duration > 0 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "TIME'S UP"
        content.body = "Your session for '\(task.activity)' is complete. Validate your completion."
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: duration, repeats: false)
        let request = UNNotificationRequest(identifier: "\(task.id.uuidString)-session", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling session notification: \(error.localizedDescription)")
            }
        }
    }
    
    func cancelSessionTimer(for task: ChecklistTask) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["\(task.id.uuidString)-session"])
    }
    
    // MARK: - Lifecycle Notifications
    
    func scheduleLifecycleNotifications(for tasks: [ChecklistTask]) {
        for task in tasks {
            guard task.status == .ash else { continue }
            
            if let scheduledStart = task.scheduledStartTime {
                let timeUntilStartWarning = scheduledStart.addingTimeInterval(-5 * 60).timeIntervalSinceNow
                
                if timeUntilStartWarning > 5 {
                    scheduleAlert(
                        id: "\(task.id.uuidString)-5minWarning",
                        title: "Upcoming Mission",
                        body: "'\(task.activity)' is scheduled to start in 5 minutes.",
                        timeInterval: timeUntilStartWarning
                    )
                }
            }
            
            if let expiration = task.expirationTime {
                let reminderOffsets: [Double] = [120, 60, 30]
                
                for offset in reminderOffsets {
                    let triggerDate = expiration.addingTimeInterval(-offset * 60)
                    let timeUntilTrigger = triggerDate.timeIntervalSinceNow
                    
                    if timeUntilTrigger > 5 {
                        scheduleAlert(
                            id: "\(task.id.uuidString)-reminder-\(Int(offset))",
                            title: "Time is Running Out",
                            body: "'\(task.activity)' expires in \(Int(offset)) minutes. Execute now.",
                            timeInterval: timeUntilTrigger
                        )
                    }
                }
            }
        }
    }
    
    func cancelLifecycleNotifications(for task: ChecklistTask) {
        let pendingIDs = [
            "\(task.id.uuidString)-5minWarning",
            "\(task.id.uuidString)-reminder-120",
            "\(task.id.uuidString)-reminder-90",
            "\(task.id.uuidString)-reminder-60",
            "\(task.id.uuidString)-reminder-30"
        ]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: pendingIDs)
    }
    
    private func scheduleAlert(id: String, title: String, body: String, timeInterval: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule \(id): \(error.localizedDescription)")
            }
        }
    }
}
