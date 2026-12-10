import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct SetUpSheet: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var disciplineManager: DisciplineManager
    @Query private var challenges: [Challenge]

    private var activeChallenge: Challenge? {
        challenges.first(where: { !$0.isCompleted })
    }

    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var goalTitle = "7 Days Discipline"

    @State private var startDate: Date = {
        Calendar.current.startOfDay(for: Date())
    }()

    @State private var endDate: Date = {
        Calendar.current.date(byAdding: .day, value: 6, to: Calendar.current.startOfDay(for: Date())) ?? Date()
    }()

    @State private var showingManageTasks = false

    private var isScheduleAdded: Bool {
        !disciplineManager.tasks.isEmpty
    }

    private var canDone: Bool {
        !goalTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && isScheduleAdded
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDarkModeEnabled ? Color(white: 0.05) : Color(white: 0.96)).ignoresSafeArea()

                Form {
                    Section(
                        header: Text("Goal Setup"),
                        footer: Text("Choose a goal title and set the dates for your challenge.")
                    ) {
                        TextField("Enter Goal Title", text: $goalTitle)
                            .foregroundColor(isDarkModeEnabled ? .white : .black)
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                    Section("Timeline") {
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                            .foregroundColor(isDarkModeEnabled ? .white : .black)

                        DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
                            .foregroundColor(isDarkModeEnabled ? .white : .black)
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                    Section(
                        header: Text("Schedule & Routine"),
                        footer: Text(
                            isScheduleAdded
                                ? "Your challenge will repeat these "
                                    + "\(disciplineManager.tasks.count) scheduled habit(s) each day."
                                : "⚠️ Schedule required: Add at least 1 task or habit to activate your challenge."
                        )
                        .foregroundColor(isScheduleAdded ? .gray : .orange)
                    ) {
                        Button {
                            showingManageTasks = true
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Set Schedule")
                                        .fontWeight(.medium)
                                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                                    if disciplineManager.tasks.isEmpty {
                                        Text("No tasks added yet (Required)")
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                    } else {
                                        Text("\(disciplineManager.tasks.count) task(s) configured")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }

                                Spacer()

                                HStack(spacing: 6) {
                                    if disciplineManager.tasks.isEmpty {
                                        Text("Add Tasks")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.orange)
                                    }
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                }
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Challenge Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.gray)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let active = activeChallenge {
                            ChallengeService.updateActiveChallenge(
                                challenge: active,
                                newTitle: goalTitle,
                                newStartDate: startDate,
                                newEndDate: endDate,
                                in: modelContext,
                                disciplineManager: disciplineManager
                            )
                        } else {
                            disciplineManager.goalTitle = goalTitle
                            disciplineManager.goalStartDate = startDate
                            disciplineManager.goalEndDate = endDate
                            _ = ChallengeService.getOrCreateActiveChallenge(
                                in: modelContext,
                                defaultTitle: goalTitle,
                                startDate: startDate,
                                endDate: endDate,
                                masterRoutine: disciplineManager.tasks
                            )
                        }
                        NotificationManager.shared.requestPermission()
                        NotificationManager.shared.updateAllNotifications(for: disciplineManager.tasks)
                        dismiss()
                    }
                    .foregroundColor(canDone ? .orange : Color.gray.opacity(0.45))
                    .fontWeight(.bold)
                    .disabled(!canDone)
                }
            }
            .sheet(isPresented: $showingManageTasks) {
                ManageTasksSheet(tasks: $disciplineManager.tasks)
            }
            .onChange(of: startDate) { _, newStartDate in
                if endDate < newStartDate {
                    endDate = Calendar.current.date(byAdding: .day, value: 6, to: newStartDate) ?? newStartDate
                }
            }
            .onAppear {
                if let active = activeChallenge {
                    goalTitle = active.title
                    startDate = active.startDate
                    endDate = active.endDate
                } else {
                    if let savedTitle = disciplineManager.goalTitle { goalTitle = savedTitle }
                    if let savedStartDate = disciplineManager.goalStartDate { startDate = savedStartDate }
                    if let savedEndDate = disciplineManager.goalEndDate { endDate = savedEndDate }
                }
            }
        }
    }
}
