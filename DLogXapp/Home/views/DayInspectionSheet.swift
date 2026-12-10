//
//  DayInspectionSheet.swift
//  DLogXapp
//
//  Created for D-Log App Store Launch.
//

import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct DayInspectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var disciplineManager: DisciplineManager
    @Query private var challenges: [Challenge]
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var currentLog: DailyLog
    var isArchived: Bool = false
    @State private var showingCalendarSheet = false

    init(log: DailyLog, isArchived: Bool = false) {
        self._currentLog = State(initialValue: log)
        self.isArchived = isArchived
    }

    private var activeChallenge: Challenge? {
        currentLog.challenge ?? challenges.first(where: { !$0.isCompleted })
    }

    private var allLogs: [DailyLog] {
        if let logs = activeChallenge?.logs, !logs.isEmpty {
            return logs.sorted(by: { $0.dayNumber < $1.dayNumber })
        }
        return [currentLog]
    }

    private var isToday: Bool { !isArchived && Calendar.current.isDateInToday(currentLog.date) }
    private var isPast: Bool {
        Calendar.current.startOfDay(for: currentLog.date) < Calendar.current.startOfDay(for: Date())
    }
    private var isFuture: Bool {
        Calendar.current.startOfDay(for: currentLog.date) > Calendar.current.startOfDay(for: Date())
    }
    private var isEditable: Bool { isToday }
    private var dailyQuote: String { DailyResourceModel.DailyQuote(dayIndex: currentLog.dayNumber).text }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: currentLog.date)
    }

    private var formattedShortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: currentLog.date)
    }

    private var completedTasksCount: Int {
        currentLog.tasks.filter { $0.status == .flame || $0.isRepaid }.count
    }

    private var formattedDuration: String {
        let seconds = Int(currentLog.totalDurationSeconds)
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else if seconds > 0 {
            return "\(seconds)s"
        }
        return "0m"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDarkModeEnabled ? Color.black : Color(white: 0.98)).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        headerStatusBanner
                        photoSection
                        quoteCard
                        learningNoteSection
                        checklistSection
                        if currentLog.totalDurationSeconds > 0 {
                            effortTimeCard
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Day \(currentLog.dayNumber)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingCalendarSheet = true
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "calendar")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                            Text(formattedShortDate)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(isDarkModeEnabled ? .white : .black)
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.orange)
                        .fontWeight(.bold)
                }
            }
            .sheet(isPresented: $showingCalendarSheet) {
                ChallengeCalendarSheet(
                    challenge: activeChallenge,
                    logs: allLogs,
                    selectedLog: $currentLog
                )
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
    }
}

// MARK: - Subviews & Visual Helpers
private extension DayInspectionSheet {
    var headerStatusBanner: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(currentLog.state == .ash && isToday ? Color.white : currentLog.state.color)
                .frame(width: 14, height: 14)
                .shadow(color: currentLog.state.color.opacity(0.8), radius: 6)

            VStack(alignment: .leading, spacing: 2) {
                Text(stateTitle)
                    .font(.subheadline).fontWeight(.bold).foregroundColor(.white)
                Text(stateSubtitle)
                    .font(.caption2).foregroundColor(.gray)
            }

            Spacer()

            if isToday {
                Text("TODAY")
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(.black)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(Color.white))
            } else if isPast || isArchived {
                Text("SEALED")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(Color(white: 0.15)))
            } else if isFuture {
                Text("UPCOMING")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(Color(white: 0.15)))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.12)))
    }

    var stateTitle: String {
        switch currentLog.state {
        case .plasma: return "Golden Day (Limits Broken)"
        case .flame: return "Flame (Core Conquered)"
        case .spark: return isToday ? "Today (Focus Day)" : "White (Partial Progress)"
        case .ash: return isToday ? "White (Day in Progress)" : (isFuture ? "Future Day" : "Grey (Untouched Day)")
        }
    }

    var stateSubtitle: String {
        switch currentLog.state {
        case .plasma: return "All Core and Add-on tasks completed"
        case .flame: return "All Core tasks completed"
        case .spark: return isToday ? "Missions active" : "Some tasks completed, but not all Core"
        case .ash: return isFuture ? "Scheduled for the future" : "No checklist tasks completed"
        }
    }

    var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PHOTO VERIFICATION")
                .font(.caption).fontWeight(.bold).foregroundColor(.gray)

            if let fileName = currentLog.photoFileName, let image = PhotoManager.shared.loadImage(named: fileName) {
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(height: 240).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.15), lineWidth: 1))
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.title2).foregroundColor(.gray)

                    Text(
                        isToday
                            ? "No photo taken yet today. Capture from Home!"
                            : "No photo captured on Day \(currentLog.dayNumber)."
                    )
                    .font(.footnote).foregroundColor(.gray)

                    Spacer()
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.10)))
            }
        }
    }

    var quoteCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("DAILY INTENTION")
                .font(.caption).fontWeight(.bold).foregroundColor(.gray)

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "quote.opening")
                    .foregroundColor(.orange).font(.footnote).padding(.top, 2)

                Text(dailyQuote)
                    .font(.subheadline).italic().foregroundColor(.orange).lineSpacing(3)

                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.12)))
        }
    }

    var learningNoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("TODAY'S LEARNING NOTE")
                    .font(.caption).fontWeight(.bold).foregroundColor(.gray)
                Spacer()
                if !isEditable {
                    Image(systemName: "lock.fill").font(.caption2).foregroundColor(.gray)
                }
            }

            if isEditable {
                ZStack(alignment: .topLeading) {
                    if (currentLog.learningNote ?? "").isEmpty {
                        Text("What did you learn today?")
                            .font(.body).foregroundColor(.gray)
                            .padding(.horizontal, 12).padding(.top, 12)
                    }

                    TextEditor(text: Binding(
                        get: { currentLog.learningNote ?? "" },
                        set: { currentLog.learningNote = $0 }
                    ))
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white)
                    .padding(8)
                    .frame(minHeight: 100)
                }
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.12)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.orange.opacity(0.4), lineWidth: 1))
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    if let note = currentLog.learningNote,
                       !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(note).font(.body).foregroundColor(.white)
                    } else {
                        Text("No learning reflection logged for this day.")
                            .font(.footnote).foregroundColor(.gray).italic()
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.12)))
            }
        }
    }

    var checklistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("CHECKLIST RECORD (\(completedTasksCount)/\(currentLog.tasks.count))")
                    .font(.caption).fontWeight(.bold).foregroundColor(.gray)
                Spacer()
                if !isEditable {
                    Text("Read Only").font(.caption2).foregroundColor(.gray)
                }
            }

            if currentLog.tasks.isEmpty {
                Text("No tasks scheduled for this day.")
                    .font(.footnote).foregroundColor(.gray).padding(.vertical, 8)
            } else {
                VStack(spacing: 10) {
                    ForEach(currentLog.tasks) { task in
                        taskRecordRow(for: task)
                    }
                }
            }
        }
    }

    @ViewBuilder
    func taskRecordRow(for task: ChecklistTask) -> some View {
        HStack(spacing: 12) {
            Text(task.timeString)
                .font(.system(.caption, design: .monospaced))
                .fontWeight(.bold).foregroundColor(.gray)
                .frame(width: 70, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.activity).font(.subheadline).fontWeight(.semibold).foregroundColor(.white)

                if task.category != .core {
                    Text("ADD-ON")
                        .font(.system(size: 9, weight: .bold)).foregroundColor(.orange)
                }
            }

            Spacer()

            if task.status == .flame || task.isRepaid {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.orange)
                    Text("DONE").font(.system(size: 10, weight: .heavy)).foregroundColor(.orange)
                }
            } else if task.status == .spark {
                Text("ACTIVE")
                    .font(.system(size: 10, weight: .heavy)).foregroundColor(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(Color.orange))
            } else {
                Text("UNTOUCHED")
                    .font(.system(size: 9, weight: .bold)).foregroundColor(.gray)
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(white: 0.12)))
    }

    var effortTimeCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.fill").foregroundColor(.blue).font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text("COMBINED SESSION EFFORT")
                    .font(.caption2).fontWeight(.bold).foregroundColor(.gray)
                Text(formattedDuration)
                    .font(.title3).fontWeight(.black).foregroundColor(.white)
            }
            Spacer()
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.12)))
    }
}
