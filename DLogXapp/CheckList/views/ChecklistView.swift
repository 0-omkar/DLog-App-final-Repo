import SwiftUI
import CoreHaptics
import SwiftData

@available(iOS 17.0, *)
struct ChecklistView: View {
    @EnvironmentObject private var disciplineManager: DisciplineManager
    @Environment(\.modelContext) private var modelContext
    @Query private var challenges: [Challenge]
    @Query private var dailyLogs: [DailyLog]

    private var activeChallenge: Challenge? {
        challenges.first(where: { !$0.isCompleted })
    }

    private var todayLog: DailyLog? {
        if let log = activeChallenge?.logs.first(where: { Calendar.current.isDateInToday($0.date) }) {
            return log
        }
        return dailyLogs.first(where: { Calendar.current.isDateInToday($0.date) })
    }

    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var isShowingAddTask = false
    @State private var isShowingManageTasks = false
    @State private var showingEndAlert = false
    @State private var showingTimeUpAlert = false
    @State private var taskPendingEnd: ChecklistTask?
    @State private var taskPendingRepay: ChecklistTask?
    @State private var showingRepayAlert = false
    @State private var showAscensionOverlay = false
    @State private var ignitedTaskIDs: Set<UUID> = []
    @State private var engine: CHHapticEngine?

    private var coreTasks: [ChecklistTask] { disciplineManager.tasks.filter { $0.category == .core } }
    private var completedTasks: Int { coreTasks.filter { $0.status == .flame || $0.isRepaid }.count }
    private var remainingTasks: Int { coreTasks.count - completedTasks }
    private var progressPercentage: Int {
        guard !coreTasks.isEmpty else { return 0 }
        return Int((Double(completedTasks) / Double(coreTasks.count)) * 100)
    }

    private var addonTasks: [ChecklistTask] { disciplineManager.tasks.filter { $0.category == .addon } }
    private var completedAddonTasks: Int { addonTasks.filter { $0.status == .flame || $0.isRepaid }.count }

    private var currentDayState: DayState {
        let allCore = !coreTasks.isEmpty && completedTasks == coreTasks.count
        let allAddons = !addonTasks.isEmpty && completedAddonTasks == addonTasks.count
        if allCore && allAddons { return .plasma }
        if allCore { return .flame }
        return .spark
    }

    var body: some View {
        ZStack {
            NavigationStack {
                mainScrollContent
                    .background((isDarkModeEnabled ? Color.black : Color(white: 0.98)).ignoresSafeArea())
                    .navigationTitle("Checklist")
                    .navigationBarTitleDisplayMode(.large)
                    .toolbar { topToolbar }
                    .sheet(isPresented: $isShowingAddTask) { AddTaskSheet(tasks: $disciplineManager.tasks) }
                    .sheet(isPresented: $isShowingManageTasks) { ManageTasksSheet(tasks: $disciplineManager.tasks) }
                    .alert(
                        "TASK EXPIRED", isPresented: $showingRepayAlert, presenting: taskPendingRepay,
                        actions: repayAlertButtons, message: repayAlertMessage
                    )
                    .alert(
                        "End Session", isPresented: $showingEndAlert, presenting: taskPendingEnd,
                        actions: endSessionAlertButtons, message: endSessionAlertMessage
                    )
                    .alert("TIME'S UP", isPresented: $showingTimeUpAlert) {
                        Button("Complete Mission") { completeSession(success: true) }
                        Button("Dismiss", role: .cancel) { taskPendingEnd = nil }
                    } message: {
                        Text("Session duration reached. Validate your completion.")
                    }
            }
            if showAscensionOverlay {
                FullScreenAscensionView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onAppear(perform: handleOnAppear)
        .onChange(of: disciplineManager.tasks) { _, newTasks in
            NotificationManager.shared.updateAllNotifications(for: newTasks)
            updateTodayLogState()
        }
        .onChange(of: progressPercentage, handleProgressChange)
    }

    // MARK: - View Builders

    private var mainScrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                headerView
                if coreTasks.isEmpty {
                    EmptyDisciplineCard { isShowingAddTask = true }
                } else {
                    ProgressSummaryCard(percentage: progressPercentage, remaining: remainingTasks)
                    coreTasksSection
                }
                if disciplineManager.tasks.contains(where: { $0.category == .addon }) {
                    addonTasksSection
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Today’s Discipline")
                .font(.title2).fontWeight(.bold)
                .foregroundColor(isDarkModeEnabled ? .white : .black)

            Text("Win the day, one battle at a time.")
                .font(.subheadline)
                .foregroundColor(isDarkModeEnabled ? .white.opacity(0.7) : .black.opacity(0.65))
        }
        .padding(.top, 10)
    }

    private var coreTasksSection: some View {
        VStack(spacing: 16) {
            ForEach($disciplineManager.tasks) { $task in
                if task.category == .core { rowView(for: $task) }
            }
        }.padding(.bottom, 10)
    }

    private var addonTasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ADD-ON")
                .font(.system(.title3, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(isDarkModeEnabled ? .white : .black)
                .padding(.top, 10)

            ForEach($disciplineManager.tasks) { $task in
                if task.category == .addon { rowView(for: $task) }
            }
        }.padding(.bottom, 10)
    }

    private func rowView(for task: Binding<ChecklistTask>) -> some View {
        TaskRowView(
            task: task,
            isIgnited: ignitedTaskIDs.contains(task.wrappedValue.id),
            onAction: { handleTaskTap(task: task.wrappedValue) },
            onRepayTap: { taskPendingRepay = task.wrappedValue; showingRepayAlert = true },
            onTimeUp: { taskPendingEnd = task.wrappedValue; showingTimeUpAlert = true }
        )
    }

    private var topToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button("Edit") { isShowingManageTasks = true }
                .foregroundColor(.orange).fontWeight(.semibold)

            Button {
                isShowingAddTask = true
            } label: { Image(systemName: "plus") }
            .foregroundColor(.orange).fontWeight(.bold)
        }
    }

    @ViewBuilder
    private func repayAlertButtons(for task: ChecklistTask) -> some View {
        ForEach(task.repaymentOptions, id: \.self) { option in
            Button(option) {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                if let index = disciplineManager.tasks.firstIndex(where: { $0.id == task.id }) {
                    withAnimation {
                        disciplineManager.tasks[index].isRepaid = true
                        disciplineManager.tasks[index].status = .flame
                        if progressPercentage == 100 { _ = ignitedTaskIDs.insert(task.id) }
                    }
                    updateTodayLogState()
                }
            }
        }
        Button("Cancel", role: .cancel) { taskPendingRepay = nil }
    }

    @ViewBuilder
    private func repayAlertMessage(for task: ChecklistTask) -> some View {
        Text("The flame for '\(task.activity)' has died. To restore your progress, complete one penalty:")
    }

    @ViewBuilder
    private func endSessionAlertButtons(for task: ChecklistTask) -> some View {
        if hasTaskReachedDuration(task) { Button("I Did It") { completeSession(success: true) } }
        Button("I Quit", role: .destructive) { completeSession(success: false) }
        Button("Not Yet", role: .cancel) { taskPendingEnd = nil }
    }

    @ViewBuilder
    private func endSessionAlertMessage(for task: ChecklistTask) -> some View {
        if hasTaskReachedDuration(task) {
            Text("Did you complete the discipline?")
        } else {
            Text(
                "You haven't reached the required duration yet. " +
                "Quitting now means you fail this session. Are you sure?"
            )
        }
    }
}

// MARK: - Logic & Actions Extension
@available(iOS 17.0, *)
private extension ChecklistView {
    func updateTodayLogState() {
        let targetState = currentDayState
        if todayLog?.state != targetState { todayLog?.state = targetState }
        todayLog?.tasks = disciplineManager.tasks
        activeChallenge?.masterRoutine = disciplineManager.tasks
        try? modelContext.save()
    }

    func handleOnAppear() {
        prepareHaptics()
        NotificationManager.shared.requestPermission()
        NotificationManager.shared.updateAllNotifications(for: disciplineManager.tasks)

        if let log = todayLog, !log.tasks.isEmpty {
            let allAsh = disciplineManager.tasks.allSatisfy { $0.status == .ash && !$0.isRepaid }
            let hasFlame = log.tasks.contains { $0.status == .flame || $0.isRepaid }
            if allAsh && hasFlame { disciplineManager.tasks = log.tasks }
        } else if let log = todayLog, log.tasks.isEmpty {
            log.tasks = disciplineManager.tasks
            try? modelContext.save()
        }

        if progressPercentage == 100 {
            let completed = disciplineManager.tasks.filter { $0.status == .flame || $0.isRepaid }
            ignitedTaskIDs = Set(completed.map { $0.id })
            showAscensionOverlay = true
        }
        updateTodayLogState()
    }

    func handleProgressChange(oldValue: Int, newValue: Int) {
        if newValue == 100 && oldValue < 100 {
            triggerCascadeIgnition()
            if let active = activeChallenge, ChallengeService.isChallengeComplete(challenge: active) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    NotificationCenter.default.post(
                        name: NSNotification.Name("TriggerChallengeCompletion"), object: nil
                    )
                }
            }
        } else if newValue < 100 {
            ignitedTaskIDs.removeAll()
            withAnimation(.easeOut(duration: 0.5)) { showAscensionOverlay = false }
        }
        updateTodayLogState()
    }

    func hasTaskReachedDuration(_ task: ChecklistTask) -> Bool {
        guard let duration = task.duration, let start = task.startTime else { return true }
        return Date().timeIntervalSince(start) >= duration
    }

    func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            print("There was an error creating the haptic engine: \(error.localizedDescription)")
        }
    }

    func playAscensionHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
            ],
            relativeTime: 0, duration: 1.2
        )
        let intensityPoints: [CHHapticParameterCurve.ControlPoint] = [
            .init(relativeTime: 0, value: 0.2), .init(relativeTime: 0.6, value: 0.6), .init(relativeTime: 1.2, value: 1)
        ]
        let sharpnessPoints: [CHHapticParameterCurve.ControlPoint] = [
            .init(relativeTime: 0, value: 0.2), .init(relativeTime: 0.8, value: 0.5), .init(relativeTime: 1.2, value: 1)
        ]
        let intensityCurve = CHHapticParameterCurve(
            parameterID: .hapticIntensityControl, controlPoints: intensityPoints, relativeTime: 0
        )
        let sharpnessCurve = CHHapticParameterCurve(
            parameterID: .hapticSharpnessControl, controlPoints: sharpnessPoints, relativeTime: 0
        )
        do {
            let pattern = try CHHapticPattern(events: [event], parameterCurves: [intensityCurve, sharpnessCurve])
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Failed to play ascension pattern: \(error.localizedDescription)")
        }
    }

    func triggerCascadeIgnition() {
        let completedTasks = disciplineManager.tasks.filter { $0.status == .flame || $0.isRepaid }
        for (index, task) in completedTasks.enumerated() {
            let delay = Double(index) * 0.25
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let generator = UIImpactFeedbackGenerator(style: .rigid)
                generator.impactOccurred()
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    _ = ignitedTaskIDs.insert(task.id)
                }
                if index == completedTasks.count - 1 {
                    playAscensionHaptic()
                    withAnimation(.easeIn(duration: 0.8)) { showAscensionOverlay = true }
                }
            }
        }
    }

    func handleTaskTap(task: ChecklistTask) {
        if task.type == .session && task.status == .spark {
            taskPendingEnd = task
            showingEndAlert = true
        } else {
            triggerAction(for: task)
        }
    }

    func completeSession(success: Bool) {
        guard let pending = taskPendingEnd,
              let index = disciplineManager.tasks.firstIndex(where: { $0.id == pending.id }) else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(success ? .success : .error)
        LiveActivityManager.shared.endActivity(completed: success)

        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            disciplineManager.tasks[index].status = success ? .flame : .ash
            disciplineManager.tasks[index].startTime = nil
            NotificationManager.shared.cancelSessionTimer(for: pending)

            if success {
                NotificationManager.shared.cancelLifecycleNotifications(for: pending)
                if let duration = pending.duration { todayLog?.totalDurationSeconds += duration }
                if progressPercentage == 100 { _ = ignitedTaskIDs.insert(pending.id) }
            } else {
                NotificationManager.shared.scheduleLifecycleNotifications(for: [disciplineManager.tasks[index]])
            }
            taskPendingEnd = nil
        }
        updateTodayLogState()
    }

    func triggerAction(for task: ChecklistTask) {
        guard let index = disciplineManager.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            if disciplineManager.tasks[index].type == .instant {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                disciplineManager.tasks[index].status = .flame
                NotificationManager.shared.cancelLifecycleNotifications(for: disciplineManager.tasks[index])
                if progressPercentage == 100 { _ = ignitedTaskIDs.insert(task.id) }
                updateTodayLogState()
            } else {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()

                for taskIndex in disciplineManager.tasks.indices
                where disciplineManager.tasks[taskIndex].status == .spark {
                    disciplineManager.tasks[taskIndex].status = .ash
                    NotificationManager.shared.cancelSessionTimer(for: disciplineManager.tasks[taskIndex])
                    NotificationManager.shared.scheduleLifecycleNotifications(
                        for: [disciplineManager.tasks[taskIndex]]
                    )
                }

                disciplineManager.tasks[index].status = .spark
                disciplineManager.tasks[index].startTime = Date()
                NotificationManager.shared.scheduleSessionTimer(for: disciplineManager.tasks[index])
                NotificationManager.shared.cancelLifecycleNotifications(for: disciplineManager.tasks[index])
                LiveActivityManager.shared.startActivity(for: disciplineManager.tasks[index])
            }
        }
    }
}
