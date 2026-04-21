import WidgetKit
import ActivityKit
import SwiftUI

// =============================================================================
// MARK: - DLog Timer Live Activity Widget
// Renders the Dynamic Island compact, expanded, minimal views + Lock Screen
// banner whenever a session task is active.
// =============================================================================

struct DLogTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DLogTimerAttributes.self) { context in
            // ─── Lock Screen / StandBy Banner ───────────────────────────────
            DLogLockScreenBanner(context: context)

        } dynamicIsland: { context in
            DynamicIsland {
                // ── Expanded (long-press) ───────────────────────────────────
                DynamicIslandExpandedRegion(.leading) {
                    ExpandedLeading(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ExpandedTrailing(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ExpandedBottom(context: context)
                }
            } compactLeading: {
                // ── Compact Left ────────────────────────────────────────────
                CompactLeading()
            } compactTrailing: {
                // ── Compact Right ───────────────────────────────────────────
                CompactTrailing(context: context)
            } minimal: {
                // ── Minimal (two activities competing) ─────────────────────
                Image(systemName: "flame.fill")
                    .foregroundStyle(
                        LinearGradient(colors: [.orange, .yellow],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .font(.caption2.weight(.black))
            }
        }
    }
}

// =============================================================================
// MARK: - Compact Views
// =============================================================================

private struct CompactLeading: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundStyle(
                    LinearGradient(colors: [.orange, Color(red: 1, green: 0.6, blue: 0)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .font(.caption.weight(.black))
        }
        .padding(.leading, 4)
    }
}

private struct CompactTrailing: View {
    let context: ActivityViewContext<DLogTimerAttributes>

    var body: some View {
        Group {
            if context.state.isCompleted {
                Text(context.state.completionLabel)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.orange)
                    .lineLimit(1)
            } else if let end = context.attributes.taskEndDate {
                // Countdown — iOS animates this automatically
                Text(timerInterval: Date.now...end, countsDown: true)
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundStyle(.orange)
                    .monospacedDigit()
            } else {
                // Elapsed — open-ended session
                Text(context.attributes.taskStartDate, style: .timer)
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundStyle(.orange)
                    .monospacedDigit()
            }
        }
        .padding(.trailing, 4)
    }
}

// =============================================================================
// MARK: - Expanded Views
// =============================================================================

private struct ExpandedLeading: View {
    let context: ActivityViewContext<DLogTimerAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Image(systemName: "flame.fill")
                .font(.title2.weight(.black))
                .foregroundStyle(
                    LinearGradient(colors: [.orange, .yellow],
                                   startPoint: .top, endPoint: .bottom)
                )
            Text(context.attributes.taskCategory == "Core Discipline" ? "CORE" : "ADD-ON")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundStyle(.orange.opacity(0.7))
                .tracking(1.5)
        }
        .padding(.leading, 6)
    }
}

private struct ExpandedTrailing: View {
    let context: ActivityViewContext<DLogTimerAttributes>

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            if context.state.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2.weight(.black))
                    .foregroundStyle(.green)
                Text("Done")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(.green.opacity(0.8))
            } else if let end = context.attributes.taskEndDate {
                Text(timerInterval: Date.now...end, countsDown: true)
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .foregroundStyle(.orange)
                    .monospacedDigit()
                Text("REMAINING")
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(.white.opacity(0.4))
                    .tracking(1)
            } else {
                Text(context.attributes.taskStartDate, style: .timer)
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .foregroundStyle(.orange)
                    .monospacedDigit()
                Text("ELAPSED")
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(.white.opacity(0.4))
                    .tracking(1)
            }
        }
        .padding(.trailing, 6)
    }
}

private struct ExpandedBottom: View {
    let context: ActivityViewContext<DLogTimerAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Divider line
            Rectangle()
                .fill(LinearGradient(
                    colors: [.orange.opacity(0), .orange.opacity(0.5), .orange.opacity(0)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .frame(height: 1)

            HStack {
                Text(context.attributes.taskName.uppercased())
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer()

                // Progress pill — shows % of duration (only when duration is set)
                if let end = context.attributes.taskEndDate {
                    let total  = context.attributes.taskEndDate!.timeIntervalSince(context.attributes.taskStartDate)
                    let now    = min(Date().timeIntervalSince(context.attributes.taskStartDate), total)
                    let pct    = total > 0 ? Int((now / total) * 100) : 0

                    Text("\(pct)%")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule().fill(.orange.opacity(0.15))
                        )
                    let _ = end // silence warning
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
    }
}

// =============================================================================
// MARK: - Lock Screen / Banner View
// =============================================================================

private struct DLogLockScreenBanner: View {
    let context: ActivityViewContext<DLogTimerAttributes>

    var body: some View {
        HStack(spacing: 16) {

            // Left — flame icon in a circle
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.orange.opacity(0.3), .clear],
                            center: .center, startRadius: 0, endRadius: 26
                        )
                    )
                    .frame(width: 52, height: 52)

                Image(systemName: "flame.fill")
                    .font(.title2.weight(.black))
                    .foregroundStyle(
                        LinearGradient(colors: [.orange, .yellow],
                                       startPoint: .top, endPoint: .bottom)
                    )
            }

            // Middle — task name + subtitle
            VStack(alignment: .leading, spacing: 3) {
                Text(context.attributes.taskName.uppercased())
                    .font(.system(.subheadline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(context.attributes.taskCategory)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
                    .textCase(.uppercase)
                    .tracking(0.8)
            }

            Spacer()

            // Right — timer
            VStack(alignment: .trailing, spacing: 2) {
                if context.state.isCompleted {
                    Text(context.state.completionLabel)
                        .font(.system(.caption, design: .rounded, weight: .black))
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.trailing)
                } else if let end = context.attributes.taskEndDate {
                    Text(timerInterval: Date.now...end, countsDown: true)
                        .font(.system(.title3, design: .monospaced, weight: .black))
                        .foregroundStyle(.orange)
                        .monospacedDigit()
                    Text("left")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.4))
                } else {
                    Text(context.attributes.taskStartDate, style: .timer)
                        .font(.system(.title3, design: .monospaced, weight: .black))
                        .foregroundStyle(.orange)
                        .monospacedDigit()
                    Text("elapsed")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            ZStack {
                // Deep black base matching Apple's Live Activity background
                Color.black

                // Subtle orange glow top-left
                RadialGradient(
                    colors: [.orange.opacity(0.12), .clear],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 200
                )
            }
        )
    }
}

// =============================================================================
// MARK: - Preview
// =============================================================================

#if DEBUG
extension DLogTimerAttributes {
    static var preview: DLogTimerAttributes {
        DLogTimerAttributes(
            taskName: "Gym Session",
            taskStartDate: Date().addingTimeInterval(-900),
            taskEndDate: Date().addingTimeInterval(2700),
            taskCategory: "Core Discipline"
        )
    }
    static var openEndedPreview: DLogTimerAttributes {
        DLogTimerAttributes(
            taskName: "iOS Development",
            taskStartDate: Date().addingTimeInterval(-1800),
            taskEndDate: nil,
            taskCategory: "Core Discipline"
        )
    }
}

extension DLogTimerAttributes.ContentState {
    static var active: DLogTimerAttributes.ContentState {
        .init(isCompleted: false, completionLabel: "")
    }
    static var done: DLogTimerAttributes.ContentState {
        .init(isCompleted: true, completionLabel: "Mission Complete 🔥")
    }
}

#Preview("Lock Screen — Countdown", as: .content,
         using: DLogTimerAttributes.preview) {
    DLogTimerLiveActivity()
} contentStates: {
    DLogTimerAttributes.ContentState.active
    DLogTimerAttributes.ContentState.done
}

#Preview("Lock Screen — Open-Ended", as: .content,
         using: DLogTimerAttributes.openEndedPreview) {
    DLogTimerLiveActivity()
} contentStates: {
    DLogTimerAttributes.ContentState.active
}
#endif
