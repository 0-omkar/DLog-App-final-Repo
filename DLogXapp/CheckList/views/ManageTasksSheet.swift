//
//  ManageTasksSheet.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//


import SwiftUI

struct ManageTasksSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var tasks: [ChecklistTask]
    @State private var isShowingAddTask = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()
                List {
                    Section {
                        ForEach(tasks) { task in
                            HStack {
                                Text(task.timeString)
                                    .font(.caption.monospaced())
                                    .foregroundColor(.gray)
                                    .frame(width: 70, alignment: .leading)
                                
                                VStack(alignment: .leading) {
                                    Text(task.activity)
                                        .foregroundColor(.white)
                                        .fontWeight(.medium)
                                    
                                    if task.category != .core {
                                        Text(task.category.rawValue)
                                            .font(.caption2)
                                            .foregroundColor(.orange)
                                    }
                                }
                            }
                            .listRowBackground(Color(white: 0.12))
                        }
                        .onDelete(perform: { tasks.remove(atOffsets: $0) })
                    } header: {
                        Text("Current schedule").foregroundColor(.gray)
                    } footer: {
                        Text("Swipe left to delete").foregroundColor(.gray).padding(.top, 4)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Manage Tasks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }.foregroundColor(.orange).bold()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isShowingAddTask = true }) {
                        Image(systemName: "plus").foregroundColor(.orange)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddTask) { AddTaskSheet(tasks: $tasks) }
        }
    }
}