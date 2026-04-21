import SwiftUI

struct SetUpSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var disciplineManager: DisciplineManager
    
    @State private var goalTitle = "120 days Discipline"
    
    @State private var startDate: Date = {
        Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 1)) ?? Date()
    }()
    
    @State private var endDate: Date = {
        Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 2)) ?? Date()
    }()
    
    @State private var showingManageTasks = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()
                
                Form {
                    // Added a footer here to act as a disclaimer
                    Section(header: Text("Goal Setup"), footer: Text("Note: The current title and timeline are based on your 120-day program. Avoid changing these unless necessary for a new mission.")) {
                        TextField("Enter Goal Title", text: $goalTitle)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                    Section("Timeline") {
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                            .foregroundColor(.white)
                        
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color(white: 0.12))
                    
                    Section {
                        Button(action: {
                            showingManageTasks = true
                        }) {
                            HStack {
                                Text("Set Schedule")
                                    .fontWeight(.medium)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .foregroundColor(.orange)
                    }
                    .listRowBackground(Color(white: 0.12))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Mission")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.gray)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        disciplineManager.goalTitle = goalTitle
                        disciplineManager.goalStartDate = startDate
                        disciplineManager.goalEndDate = endDate
                        dismiss()
                    }
                    .foregroundColor(.orange)
                    .disabled(goalTitle.isEmpty)
                }
            }
            .sheet(isPresented: $showingManageTasks) {
                ManageTasksSheet(tasks: $disciplineManager.tasks)
            }
        }
    }
}
