//
//  AddTaskSheet.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//

import SwiftUI

struct AddTaskSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var tasks: [ChecklistTask]
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    @State private var taskName = ""
    @State private var selectedDate = Date()
    @State private var selectedType: TaskType = .instant
    @State private var hasFixedDuration: Bool = true
    @State private var sessionDurationMinutes: Int = 30
    @State private var selectedFrequency: TaskFrequency = .today
    @State private var selectedCategory: TaskCategory = .core

    @State private var newPenalty = ""
    @State private var repaymentOptions: [String] = [
        "10 Pushups",
        "No Social Media for 1 hr",
        "Cold Shower"
    ]

    private var isPenaltyEmpty: Bool {
        newPenalty.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDarkModeEnabled ? Color(white: 0.05) : Color(white: 0.96)).ignoresSafeArea()
                Form {
                    Section("Task Details") {
                        TextField("Task Name", text: $taskName)
                            .foregroundColor(isDarkModeEnabled ? .white : .black)

                        DatePicker("Target Time", selection: $selectedDate, displayedComponents: .hourAndMinute)

                        Picker("Type", selection: $selectedType) {
                            ForEach(TaskType.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                        .pickerStyle(.segmented)

                        // Informational explanation of selected task type
                        if selectedType == .instant {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "bolt.fill")
                                    .foregroundColor(.yellow)
                                    .font(.subheadline)
                                    .padding(.top, 2)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Instant Habit")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                                    Text(
                                        "Quick check-in completed in one tap "
                                        + "(e.g. drink water, take vitamins, read). No timer needed."
                                    )
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .padding(.vertical, 4)
                        } else {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "stopwatch.fill")
                                    .foregroundColor(.orange)
                                    .font(.subheadline)
                                    .padding(.top, 2)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Focus Session")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                                    Text(
                                        "Durational activity (e.g. gym, study, deep work). "
                                        + "Launches live timer with Dynamic Island & Lock Screen Live Activity."
                                    )
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        if selectedType == .session {
                            Toggle("Fixed Duration", isOn: $hasFixedDuration)
                                .tint(.orange)

                            if hasFixedDuration {
                                Stepper(value: $sessionDurationMinutes, in: 5...1440, step: 5) {
                                    HStack {
                                        Text("Duration").foregroundColor(isDarkModeEnabled ? .white : .black)
                                        Spacer()
                                        Text("\(sessionDurationMinutes) min")
                                            .foregroundColor(.orange)
                                            .fontWeight(.bold)
                                    }
                                }
                            } else {
                                HStack {
                                    Text("Duration")
                                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                                    Spacer()
                                    Text("Open-ended")
                                        .foregroundColor(.gray)
                                        .italic()
                                }
                            }
                        }
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                    Section(
                        header: Text("Priority"),
                        footer: Text(selectedCategory == .core
                            ? "🔥 Core tasks are your daily non-negotiables. "
                                + "Completing all core tasks turns today's grid dot Orange."
                            : "🟡 Add-on tasks are bonus challenges. "
                                + "Completing all core + all add-on tasks turns today's grid dot Golden Plasma.")
                            .foregroundColor(.gray)
                    ) {
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(TaskCategory.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                    Section(
                        header: Text("Recurrence"),
                        footer: Text(selectedFrequency == .daily
                            ? "Repeats every day throughout your challenge."
                            : "One-off task for today only.")
                            .foregroundColor(.gray)
                    ) {
                        Picker("Frequency", selection: $selectedFrequency) {
                            ForEach(TaskFrequency.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                    Section(
                        header: Text("Penalty Options (If Task Expires)"),
                        footer: Text("These will be shown if the task expires to let you restore your progress.")
                    ) {
                        ForEach(repaymentOptions, id: \.self) { option in
                            Text(option).foregroundColor(isDarkModeEnabled ? .white : .black)
                        }
                        .onDelete { indices in
                            repaymentOptions.remove(atOffsets: indices)
                        }

                        HStack {
                            TextField("Add new penalty...", text: $newPenalty)
                                .foregroundColor(isDarkModeEnabled ? .white : .black)

                            Button {
                                let trimmed = newPenalty.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty && !repaymentOptions.contains(trimmed) {
                                    repaymentOptions.append(trimmed)
                                    newPenalty = ""
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(isPenaltyEmpty ? .gray : .orange)
                            }
                            .disabled(isPenaltyEmpty)
                        }
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                }
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.gray)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {

                        let duration: TimeInterval? = (selectedType == .session && hasFixedDuration)
                            ? TimeInterval(sessionDurationMinutes * 60)
                            : nil

                        let newTask = ChecklistTask(
                            date: selectedDate,
                            activity: taskName,
                            type: selectedType,
                            frequency: selectedFrequency,
                            category: selectedCategory,
                            status: .ash,
                            startTime: nil,
                            isRepaid: false,
                            duration: duration,
                            repaymentOptions: repaymentOptions
                        )
                        tasks.append(newTask)
                        tasks.sort { $0.date < $1.date }
                        dismiss()
                    }
                    .disabled(taskName.isEmpty)
                    .foregroundColor(.orange)
                }
            }
        }
    }
}
