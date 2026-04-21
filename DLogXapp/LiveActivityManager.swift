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

        // ── Debug diagnostics ──────────────────────────────────────────────
        print("╔══ [LiveActivity] startActivity called ══════════════════════╗")
        print("║  Task:                \(task.activity)")
        print("║  areActivitiesEnabled: \(info.areActivitiesEnabled)")
        print("║  frequentPushesEnabled:\(info.frequentPushesEnabled)")
        print("╚═════════════════════════════════════════════════════════════╝")

        guard info.areActivitiesEnabled else {
            print("⛔ [LiveActivity] areActivitiesEnabled = false.")
            print("   → Check that NSSupportsLiveActivities = YES is in Info.plist")
            print("   → Rebuild the app after adding the key")
            return
        }

        // End previous if any
        endActivity(completed: false)

        let startDate = task.startTime ?? Date()
        let endDate: Date? = task.duration.map { startDate.addingTimeInterval($0) }

        print("🟠 [LiveActivity] Requesting activity...")
        print("   startDate: \(startDate)")
        print("   endDate:   \(String(describing: endDate))")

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
            print("✅ [LiveActivity] Started successfully — ID: \(activity.id)")
        } catch let error as ActivityAuthorizationError {
            print("⛔ [LiveActivity] AuthorizationError: \(error)")
            if error == .unsupported {
                print("   → This device/OS doesn't support Live Activities")
            } else {
                print("   → Unexpected authorization error: \(error)")
            }
        } catch {
            print("⛔ [LiveActivity] Request failed: \(error.localizedDescription)")
            print("   Full error: \(error)")
        }
    }

    // MARK: - End

    func endActivity(completed: Bool) {
        guard let activity = currentActivity else { return }

        print("🏁 [LiveActivity] Ending activity (completed: \(completed))")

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
            print("✅ [LiveActivity] Ended successfully")
        }

        currentActivity = nil
    }
}
