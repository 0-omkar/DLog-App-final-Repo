import ActivityKit
import Foundation
import Combine

// =============================================================================
// MARK: - Live Activity Manager
// Singleton that owns the lifecycle of the DLog Timer Live Activity.
// Only lives in the main app target (DLogXapp).
// =============================================================================

@available(iOS 16.2, *)
final class LiveActivityManager: ObservableObject {

    static let shared = LiveActivityManager()
    private init() {}

    private var currentActivity: Activity<DLogTimerAttributes>?

    // MARK: - Start

    func startActivity(for task: ChecklistTask) {
        let info = ActivityAuthorizationInfo()

        #if DEBUG
        print("╔══ [LiveActivity] startActivity called ══════════════════════╗")
        print("║  Task:                \(task.activity)")
        print("║  areActivitiesEnabled: \(info.areActivitiesEnabled)")
        print("║  frequentPushesEnabled:\(info.frequentPushesEnabled)")
        print("╚═════════════════════════════════════════════════════════════╝")
        #endif

        guard info.areActivitiesEnabled else {
            #if DEBUG
            print("⛔ [LiveActivity] areActivitiesEnabled = false. Check NSSupportsLiveActivities in Info.plist")
            #endif
            return
        }

        // End previous if any
        endActivity(completed: false)

        let startDate = task.startTime ?? Date()
        let endDate: Date? = task.duration.map { startDate.addingTimeInterval($0) }

        #if DEBUG
        print("🟠 [LiveActivity] Requesting activity for \(task.activity)...")
        #endif

        let attributes = DLogTimerAttributes(
            taskName: task.activity,
            taskStartDate: startDate,
            taskEndDate: endDate,
            taskCategory: task.category.rawValue
        )

        let initialState = DLogTimerAttributes.ContentState(
            isCompleted: false,
            completionLabel: ""
        )

        do {
            let activity = try Activity<DLogTimerAttributes>.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: endDate),
                pushType: nil
            )
            currentActivity = activity
            #if DEBUG
            print("✅ [LiveActivity] Started successfully — ID: \(activity.id)")
            #endif
        } catch let error as ActivityAuthorizationError {
            #if DEBUG
            print("⛔ [LiveActivity] AuthorizationError: \(error)")
            #endif
        } catch {
            #if DEBUG
            print("⛔ [LiveActivity] Request failed: \(error.localizedDescription)")
            #endif
        }
    }

    // MARK: - End

    func endActivity(completed: Bool) {
        guard let activity = currentActivity else { return }

        let finalState = DLogTimerAttributes.ContentState(
            isCompleted: true,
            completionLabel: completed ? "Mission Complete 🔥" : "Session Ended"
        )

        let finalContent = ActivityContent(state: finalState, staleDate: nil)
        let dismissPolicy: ActivityUIDismissalPolicy = completed
            ? .after(Date().addingTimeInterval(5))
            : .immediate

        Task {
            await activity.end(finalContent, dismissalPolicy: dismissPolicy)
            #if DEBUG
            print("✅ [LiveActivity] Ended successfully")
            #endif
        }

        currentActivity = nil
    }
}
