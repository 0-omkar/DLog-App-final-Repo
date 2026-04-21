import SwiftUI
import CoreHaptics
import SwiftData

@available(iOS 17.0, *)
struct ChecklistView: View {
    @EnvironmentObject private var disciplineManager: DisciplineManager
    @Environment(\.modelContext) private var modelContext
    @Query private var dailyLogs: [DailyLog]
    
    private var todayLog: DailyLog? {
        dailyLogs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: Date()) })
    }
    
    @State private var isShowingAddTask = false
    @State private var isShowingManageTasks = false
    @State private var showingEndAlert = false
    @State private var showingTimeUpAlert = false
    @State private var taskPendingEnd: ChecklistTask?
    @State private var taskPendingRepay: ChecklistTask? = nil
    @State private var showingRepayAlert = false
    @State private var showAscensionOverlay = false
    
    @State private var ignitedTaskIDs: Set<UUID> = []
    
    // Haptics State
    @State private var engine: CHHapticEngine?

    private var coreTasks: [ChecklistTask] { disciplineManager.tasks.filter { $0.category == .core } }
    private var completedTasks: Int { coreTasks.filter { $0.status == .flame || $0.isRepaid }.count }
    private var remainingTasks: Int { coreTasks.count - completedTasks }
    private var progressPercentage: Int {
        guard !coreTasks.isEmpty else { return 0 }
        return Int((Double(completedTasks) / Double(coreTasks.count)) * 100)
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            ZStack {
                NavigationStack {
                    mainScrollContent
                        .navigationTitle("Checklist")
                        .navigationBarTitleDisplayMode(.large)
                        .toolbar { topToolbar }
                        .sheet(isPresented: $isShowingAddTask) { AddTaskSheet(tasks: $disciplineManager.tasks) }
                        .sheet(isPresented: $isShowingManageTasks) { ManageTasksSheet(tasks: $disciplineManager.tasks) }
                        // ALERTS
                        .alert("TASK EXPIRED", isPresented: $showingRepayAlert, presenting: taskPendingRepay) { task in
                            repayAlertButtons(for: task)
                        } message: { task in
                            Text("The flame for '\(task.activity)' has died. To restore your progress, complete one penalty:")
                        }
                        .alert("End Session", isPresented: $showingEndAlert, presenting: taskPendingEnd) { task in
                            endSessionAlertButtons(for: task)
                        } message: { task in
                            endSessionAlertMessage(for: task)
                        }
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
            }
            .onChange(of: progressPercentage, handleProgressChange)
        } else {
            Text("This app requires iOS 17.0 or newer.")
        }
    }
    
    //View Builders
    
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
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Today’s Discipline")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text("Win the day, one battle at a time.")
                .font(.subheadline)
                .foregroundColor(.white)
        }
        .padding(.top, 10)
    }
    
    private var coreTasksSection: some View {
        VStack(spacing: 16) {
            ForEach($disciplineManager.tasks) { $task in
                if task.category == .core {
                    TaskRowView(
                        task: $task,
                        isIgnited: ignitedTaskIDs.contains(task.id),
                        onAction: { handleTaskTap(task: task) },
                        onRepayTap: {
                            taskPendingRepay = task
                            showingRepayAlert = true
                        },
                        onTimeUp: {
                            taskPendingEnd = task
                            showingTimeUpAlert = true
                        }
                    )
                }
            }
        }
        .padding(.bottom, 10)
    }
    
    private var addonTasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ADD-ON")
                .font(.system(.title3, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.top, 10)
            
            ForEach($disciplineManager.tasks) { $task in
                if task.category == .addon {
                    TaskRowView(
                        task: $task,
                        isIgnited: ignitedTaskIDs.contains(task.id),
                        onAction: { handleTaskTap(task: task) },
                        onRepayTap: {
                            taskPendingRepay = task
                            showingRepayAlert = true
                        },
                        onTimeUp: {
                            taskPendingEnd = task
                            showingTimeUpAlert = true
                        }
                    )
                }
            }
        }
    }
    
    private var topToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button("Edit") { isShowingManageTasks = true }
                .foregroundColor(.orange)
                .fontWeight(.semibold)
            
            Button(action: { isShowingAddTask = true }) {
                Image(systemName: "plus")
            }
            .foregroundColor(.orange)
            .fontWeight(.bold)
        }
    }
    
    @ViewBuilder
    private func repayAlertButtons(for task: ChecklistTask) -> some View {
        ForEach(task.repaymentOptions, id: \.self) { option in
            Button(option) {
                let impactGenerator = UIImpactFeedbackGenerator(style: .heavy)
                impactGenerator.impactOccurred()
                
                let notificationGenerator = UINotificationFeedbackGenerator()
                notificationGenerator.notificationOccurred(.success)
                
                if let index = disciplineManager.tasks.firstIndex(where: { $0.id == task.id }) {
                    withAnimation {
                        disciplineManager.tasks[index].isRepaid = true
                        disciplineManager.tasks[index].status = .flame
                        if progressPercentage == 100 {
                            _ = ignitedTaskIDs.insert(task.id)
                        }
                    }
                }
            }
        }
        Button("Cancel", role: .cancel) { taskPendingRepay = nil }
    }
    
    @ViewBuilder
    private func endSessionAlertButtons(for task: ChecklistTask) -> some View {
        if hasTaskReachedDuration(task) {
            Button("I Did It") { completeSession(success: true) }
        }
        Button("I Quit", role: .destructive) { completeSession(success: false) }
        Button("Not Yet", role: .cancel) { taskPendingEnd = nil }
    }
    
    @ViewBuilder
    private func endSessionAlertMessage(for task: ChecklistTask) -> some View {
        if hasTaskReachedDuration(task) {
            Text("Did you complete the discipline?")
        } else {
            Text("You haven't reached the required duration yet. Quitting now means you fail this session. Are you sure?")
        }
    }
    
    //Logic Functions
    
    private func handleOnAppear() {
        prepareHaptics()
        NotificationManager.shared.requestPermission()
    
        NotificationManager.shared.updateAllNotifications(for: disciplineManager.tasks)
        
        if progressPercentage == 100 {
            let completed = disciplineManager.tasks.filter { $0.status == .flame || $0.isRepaid }
            ignitedTaskIDs = Set(completed.map { $0.id })
            showAscensionOverlay = true
            if todayLog?.state != .flame {
                todayLog?.state = .flame
            }
        } else {
            if todayLog?.state != .ash {
                todayLog?.state = .ash
            }
        }
    }
    
    private func handleProgressChange(oldValue: Int, newValue: Int) {
        if newValue == 100 && oldValue < 100 {
            triggerCascadeIgnition()
            todayLog?.state = .flame
        } else if newValue < 100 {
            ignitedTaskIDs.removeAll()
            withAnimation(.easeOut(duration: 0.5)) { showAscensionOverlay = false }
            todayLog?.state = .ash
        }
    }
    
    private func hasTaskReachedDuration(_ task: ChecklistTask) -> Bool {
        guard let duration = task.duration, let start = task.startTime else { return true }
        return Date().timeIntervalSince(start) >= duration
    }
    
    //Core Haptics Logic
    
    private func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            print("There was an error creating the haptic engine: \(error.localizedDescription)")
        }
    }
    
    private func playAscensionHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
            ],
            relativeTime: 0,
            duration: 1.2
        )
        
        let intensityCurve = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
            .init(relativeTime: 0.0, value: 0.2),
            .init(relativeTime: 0.6, value: 0.6),
            .init(relativeTime: 1.2, value: 1.0)
        ], relativeTime: 0)
        
        let sharpnessCurve = CHHapticParameterCurve(parameterID: .hapticSharpnessControl, controlPoints: [
            .init(relativeTime: 0.0, value: 0.2),
            .init(relativeTime: 0.8, value: 0.5),
            .init(relativeTime: 1.2, value: 1.0)
        ], relativeTime: 0)
        
        do {
            let pattern = try CHHapticPattern(events: [event], parameterCurves: [intensityCurve, sharpnessCurve])
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Failed to play ascension pattern: \(error.localizedDescription)")
        }
    }
    
    private func triggerCascadeIgnition() {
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
                    
                    withAnimation(.easeIn(duration: 0.8)) {
                        showAscensionOverlay = true
                    }
                }
            }
        }
    }
    
    private func handleTaskTap(task: ChecklistTask) {
        if task.type == .session && task.status == .spark {
            taskPendingEnd = task
            showingEndAlert = true
        } else {
            triggerAction(for: task)
        }
    }
    
    private func completeSession(success: Bool) {
        guard let pending = taskPendingEnd, let index = disciplineManager.tasks.firstIndex(where: { $0.id == pending.id }) else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(success ? .success : .error)

        // 🏝️ End Live Activity before mutating state
        if #available(iOS 16.2, *) {
            LiveActivityManager.shared.endActivity(completed: success)
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            disciplineManager.tasks[index].status = success ? .flame : .ash
            disciplineManager.tasks[index].startTime = nil

            NotificationManager.shared.cancelSessionTimer(for: pending)

            if success {
                NotificationManager.shared.cancelLifecycleNotifications(for: pending)
                if progressPercentage == 100 {
                    _ = ignitedTaskIDs.insert(pending.id)
                }
            } else {
                NotificationManager.shared.scheduleLifecycleNotifications(for: [disciplineManager.tasks[index]])
            }
            taskPendingEnd = nil
        }
    }
    
    private func triggerAction(for task: ChecklistTask) {
        guard let index = disciplineManager.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            if disciplineManager.tasks[index].type == .instant {
                let impactGenerator = UIImpactFeedbackGenerator(style: .heavy)
                impactGenerator.impactOccurred()

                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)

                disciplineManager.tasks[index].status = .flame
                NotificationManager.shared.cancelLifecycleNotifications(for: disciplineManager.tasks[index])

                if progressPercentage == 100 {
                    _ = ignitedTaskIDs.insert(task.id)
                }
            } else {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()

                // End any currently active session (and its Live Activity)
                for i in disciplineManager.tasks.indices {
                    if disciplineManager.tasks[i].status == .spark {
                        disciplineManager.tasks[i].status = .ash
                        NotificationManager.shared.cancelSessionTimer(for: disciplineManager.tasks[i])
                        NotificationManager.shared.scheduleLifecycleNotifications(for: [disciplineManager.tasks[i]])
                    }
                }

                // Start new session
                disciplineManager.tasks[index].status = .spark
                disciplineManager.tasks[index].startTime = Date()

                NotificationManager.shared.scheduleSessionTimer(for: disciplineManager.tasks[index])
                NotificationManager.shared.cancelLifecycleNotifications(for: disciplineManager.tasks[index])

                // 🏝️ Launch Live Activity on Dynamic Island
                if #available(iOS 16.2, *) {
                    LiveActivityManager.shared.startActivity(for: disciplineManager.tasks[index])
                }
            }
        }
    }
}
