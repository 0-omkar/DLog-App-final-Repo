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
                Color(white: 0.05).ignoresSafeArea()
                Form {
                    Section("Task Details") {
                        TextField("Task Name", text: $taskName)
                            .foregroundColor(.white)
                        
                        DatePicker("Target Time", selection: $selectedDate, displayedComponents: .hourAndMinute)
                        
                        Picker("Type", selection: $selectedType) {
                            ForEach(TaskType.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                   
                        if selectedType == .session {
                            Toggle("Fixed Duration", isOn: $hasFixedDuration)
                                .tint(.orange)
                            
                            if hasFixedDuration {
                                Stepper(value: $sessionDurationMinutes, in: 5...1440, step: 5) {
                                    HStack {
                                        Text("Duration").foregroundColor(.white)
                                        Spacer()
                                        Text("\(sessionDurationMinutes) min")
                                            .foregroundColor(.orange)
                                            .fontWeight(.bold)
                                    }
                                }
                            } else {
                                HStack {
                                    Text("Duration")
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("Open-ended")
                                        .foregroundColor(.gray)
                                        .italic()
                                }
                            }
                        }
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                    Section("Priority") {
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(TaskCategory.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                    Section("Recurrence") {
                        Picker("Frequency", selection: $selectedFrequency) {
                            ForEach(TaskFrequency.allCases, id: \.self) {
                                Text($0.rawValue).tag($0)
                            }
                        }
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                    Section(header: Text("Penalty Options (If Task Expires)"), footer: Text("These will be shown if the task expires to let you restore your progress.")) {
                        ForEach(repaymentOptions, id: \.self) { option in
                            Text(option).foregroundColor(.white)
                        }
                        .onDelete { indices in
                            repaymentOptions.remove(atOffsets: indices)
                        }
                        
                        HStack {
                            TextField("Add new penalty...", text: $newPenalty)
                                .foregroundColor(.white)
                            
                            Button(action: {
                                let trimmed = newPenalty.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty && !repaymentOptions.contains(trimmed) {
                                    repaymentOptions.append(trimmed)
                                    newPenalty = ""
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(isPenaltyEmpty ? .gray : .orange)
                            }
                            .disabled(isPenaltyEmpty)
                        }
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(.gray)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                  
                        let duration: TimeInterval? = (selectedType == .session && hasFixedDuration) ? TimeInterval(sessionDurationMinutes * 60) : nil
                        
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
