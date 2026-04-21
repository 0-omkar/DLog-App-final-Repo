//
//  TaskRowView.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//


import SwiftUI
import Combine

@available(iOS 17.0, *)
struct TaskRowView: View {
    @Binding var task: ChecklistTask
    var isIgnited: Bool
    var onAction: () -> Void
    var onRepayTap: () -> Void
    var onTimeUp: () -> Void
    
    @State private var hasAlertedForTime = false
    
    private var isLocked: Bool { task.isExpired }
    
    private var backgroundColor: Color {
        if isLocked { return Color.gray.opacity(0.15) }
        if task.status == .flame { return isIgnited ? task.status.color : .white }
        return task.status.color
    }
    
    private var textColor: Color {
        isLocked ? .gray : (task.status == .ash ? .gray : .black)
    }
    
    private var titleColor: Color {
        isLocked ? .gray.opacity(0.8) : (task.status == .ash ? .white : .black)
    }
    
    var body: some View {
        HStack(spacing: 15) {
            Text(task.timeString)
                .font(.system(.caption, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(textColor)
                .frame(width: 75, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(task.activity.uppercased())
                    .font(.system(.subheadline, design: .default))
                    .fontWeight(.black)
                    .foregroundColor(titleColor)
                    
                
                if task.status == .spark, let start = task.startTime {
                    TimelineView(.periodic(from: start, by: 1)) { context in
                        let elapsed = context.date.timeIntervalSince(start)
                        
                        if let duration = task.duration {
                            let remaining = max(0, Int(duration - elapsed))
                            let h = remaining / 3600
                            let m = (remaining % 3600) / 60
                            let s = remaining % 60
                            Text(String(format: "%02d:%02d:%02d", h, m, s))
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(remaining == 0 ? .red : .black.opacity(0.6))
                        } else {
                            let diff = Int(elapsed)
                            let h = diff / 3600
                            let m = (diff % 3600) / 60
                            let s = diff % 60
                            Text(String(format: "%02d:%02d:%02d", h, m, s))
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.black.opacity(0.6))
                        }
                    }
                    .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
                        if let duration = task.duration, let start = task.startTime, !hasAlertedForTime {
                            let elapsed = Date().timeIntervalSince(start)
                            if elapsed >= duration {
                                hasAlertedForTime = true
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.warning)
                                onTimeUp()
                            }
                        }
                    }
                }
            }
            Spacer()
            
            if isLocked {
                Image(systemName: "lock.fill").foregroundColor(.gray).font(.title3)
            } else {
                actionButton
            }
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 20)
        .background(RoundedRectangle(cornerRadius: 18).fill(backgroundColor))
        .shadow(color: .black.opacity(0.4), radius: 8, x: 0, y: 4)
        .contentShape(Rectangle())
        .onTapGesture {
            if isLocked { onRepayTap() }
        }
        .onChange(of: task.status) { _, newStatus in
            if newStatus == .spark { hasAlertedForTime = false }
        }
    }
    
    @ViewBuilder
    private var actionButton: some View {
        Button(action: onAction) {
            if task.status == .flame {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.black)
            } else if task.type == .instant {
                Image(systemName: "circle")
                    .font(.title2)
                    .foregroundColor(task.status == .ash ? .gray : .black)
            } else {
                Text(task.status == .spark ? "END" : "START")
                    .font(.caption).fontWeight(.black)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().stroke(task.status == .ash ? Color.gray : Color.black, lineWidth: 2))
                    .foregroundColor(task.status == .ash ? .gray : .black)
            }
        }
        .buttonStyle(.plain)
        .disabled(task.status == .flame)
    }
}
