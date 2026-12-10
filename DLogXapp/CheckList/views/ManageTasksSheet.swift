//
//  ManageTasksSheet.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//

import SwiftUI
import TipKit

@available(iOS 17.0, *)
struct ManageTasksSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var tasks: [ChecklistTask]
    @State private var isShowingAddTask = false

    private let scheduleTip = ScheduleTaskTypeTip()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()

                if tasks.isEmpty {
                    emptyScheduleView
                } else {
                    scheduleListView
                }
            }
            .navigationTitle("Manage Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.orange)
                        .bold()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingAddTask = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundColor(.orange)
                            .font(.body.weight(.bold))
                    }
                }
            }
            .sheet(isPresented: $isShowingAddTask) {
                AddTaskSheet(tasks: $tasks)
            }
        }
    }

    // MARK: - Empty State View
    private var emptyScheduleView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // TipView
                TipView(scheduleTip)
                    .tipBackground(Color(white: 0.12))
                    .padding(.top, 10)

                VStack(spacing: 12) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)

                    Text("Build Your Daily Routine")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Add the daily habits and sessions you commit to completing each day of your challenge.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 10)

                // Add Task Button
                Button {
                    isShowingAddTask = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.headline)
                        Text("Add First Task")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.orange)
                    .cornerRadius(16)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .padding(.bottom, 24)
        }
    }

    // MARK: - List View
    private var scheduleListView: some View {
        List {
            Section {
                TipView(scheduleTip)
                    .tipBackground(Color(white: 0.12))
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section {
                ForEach(tasks) { task in
                    HStack(spacing: 12) {
                        Text(task.timeString)
                            .font(.caption.monospaced())
                            .foregroundColor(.gray)
                            .frame(width: 60, alignment: .leading)

                        // Type Icon
                        Image(systemName: task.type == .instant ? "bolt.fill" : "stopwatch.fill")
                            .font(.caption)
                            .foregroundColor(task.type == .instant ? .yellow : .orange)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.activity)
                                .foregroundColor(.white)
                                .fontWeight(.medium)

                            HStack(spacing: 6) {
                                Text(task.type == .instant ? "Instant" : "Session")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.gray)

                                if let dur = task.duration {
                                    Text("• \(Int(dur / 60)) min")
                                        .font(.system(size: 10))
                                        .foregroundColor(.orange)
                                }

                                if task.category != .core {
                                    Text("• \(task.category.rawValue)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.yellow)
                                }
                            }
                        }
                    }
                    .listRowBackground(Color(white: 0.12))
                }
                .onDelete(perform: { tasks.remove(atOffsets: $0) })
            } header: {
                Text("Current schedule (\(tasks.count))").foregroundColor(.gray)
            } footer: {
                Text("Swipe left to delete tasks. Tap + to add new habits.").foregroundColor(.gray).padding(.top, 4)
            }
        }
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }
}
