import ActivityKit
import Foundation

// =============================================================================
// MARK: - DLog Timer Activity Attributes
// Add this file to BOTH the DLogXapp target AND the DLogWidget target.
// =============================================================================

nonisolated struct DLogTimerAttributes: ActivityAttributes {

    // MARK: Dynamic State (can be updated while activity is live)
    public struct ContentState: Codable, Hashable {
        /// Set to true when the session ends — triggers the dismissal animation
        var isCompleted: Bool
        /// Human-readable completion label shown on dismissal banner
        var completionLabel: String
    }

    // MARK: Static Data (set once at activity creation)
    /// Display name of the task, e.g. "Gym Session"
    var taskName: String
    /// Exactly when the user pressed START
    var taskStartDate: Date
    /// taskStartDate + duration, or nil for open-ended sessions.
    /// When non-nil, the UI shows a countdown; otherwise shows elapsed time.
    var taskEndDate: Date?
    /// Category label for the subtitle line
    var taskCategory: String
}
