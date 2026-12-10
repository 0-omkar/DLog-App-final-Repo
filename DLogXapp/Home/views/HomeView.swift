import SwiftUI
import SwiftData
import TipKit

@available(iOS 17.0, *)
struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var challenges: [Challenge]
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var showingInfo = false
    @State private var showingSetUp = false
    @State private var showingProfile = false
    @Binding var selectedTab: Int
    @EnvironmentObject private var disciplineManager: DisciplineManager

    private let gridTip = GridExplorationTip()
    private let photoTip = IdentityPhotoTip()

    private var activeChallenge: Challenge? {
        challenges.first(where: { !$0.isCompleted })
    }

    private var activeLogs: [DailyLog] {
        activeChallenge?.logs.sorted(by: { $0.dayNumber < $1.dayNumber }) ?? []
    }

    private var todayLog: DailyLog? {
        activeLogs.first(where: { Calendar.current.isDateInToday($0.date) })
    }

    private var activeStartDate: Date {
        if let challengeStart = activeChallenge?.startDate { return challengeStart }
        if let start = disciplineManager.goalStartDate { return start }
        return Calendar.current.startOfDay(for: Date())
    }

    private var activeEndDate: Date {
        if let challengeEnd = activeChallenge?.endDate { return challengeEnd }
        if let end = disciplineManager.goalEndDate { return end }
        return Calendar.current.date(byAdding: .day, value: 6, to: activeStartDate) ?? Date()
    }

    private var goalProgress: (percent: Int, remaining: Int) {
        let calendar = Calendar.current
        let now = Date()

        let start = activeStartDate
        let end = activeEndDate

        let totalDays = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: end)
        ).day ?? 0
        let adjustedTotal = max(1, totalDays + 1)

        if now < start { return (0, adjustedTotal) }
        if now > end { return (100, 0) }

        let passedDays = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: now)
        ).day ?? 0

        let percent = Int((Double(passedDays) / Double(adjustedTotal)) * 100)
        let remaining = adjustedTotal - passedDays
        return (percent, remaining)
    }

    private var cardSpacing: CGFloat {
        UIScreen.main.bounds.height < 750 ? 14 : 20
    }

    private var hasActiveChallenge: Bool {
        activeChallenge != nil && !disciplineManager.tasks.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: cardSpacing) {

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            let title = hasActiveChallenge
                                ? (activeChallenge?.title ?? "7 DAYS CHALLENGE")
                                : "D-LOG DISCIPLINE"
                            Text(title.uppercased())
                                .font(.title2)
                                .fontWeight(.black)
                                .foregroundColor(isDarkModeEnabled ? .white : .black)
                                .padding(.top, 10)
                        }

                        Spacer()

                        if hasActiveChallenge {
                            Button {
                                showingSetUp = true
                            } label: {
                                HStack(spacing: 4) {
                                    Text("Set Up")
                                    Image(systemName: "chevron.right")
                                }
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.gray)
                                .padding(.top, 10)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if hasActiveChallenge {
                        VStack(alignment: .leading, spacing: 20) {
                            TipView(gridTip)
                                .tipBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                            VStack(spacing: 12) {
                                FitnessLifeGridView(cells: activeLogs)

                                HStack {
                                    Text("\(goalProgress.percent)% COMPLETED").foregroundColor(.orange)
                                    Spacer()
                                    Text("\(goalProgress.remaining) DAYS REMAINING").foregroundColor(.gray)
                                }
                                .font(.caption).fontWeight(.bold).padding(.horizontal, 4)
                            }

                            TipView(photoTip)
                                .tipBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)

                            IdentityCardView(selectedDate: Date())
                            TodaysLearningView(todayLog: todayLog).padding(.bottom, 20)
                        }
                    } else {
                        EmptyHomeChallengeCard {
                            showingSetUp = true
                        }
                        .padding(.top, 10)
                    }
                }
                .padding(.horizontal, 20)
            }
            .background((isDarkModeEnabled ? Color.black : Color(white: 0.98)).ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingProfile = true
                    } label: {
                        Image("phoenix_logo")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 26, height: 22)
                            .foregroundColor(.orange)
                    }
                }
            }
            .onAppear { loadData() }
            .onChange(of: disciplineManager.goalStartDate) { _, newStart in
                if let start = newStart, let active = activeChallenge {
                    active.startDate = start
                    try? modelContext.save()
                }
            }
            .onChange(of: disciplineManager.goalEndDate) { _, newEnd in
                if let end = newEnd, let active = activeChallenge {
                    active.endDate = end
                    try? modelContext.save()
                }
            }
            .sheet(isPresented: $showingSetUp) { SetUpSheet() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenChallengeSetUp"))) { _ in
                DispatchQueue.main.async {
                    showingSetUp = true
                }
            }
            .sheet(isPresented: $showingProfile) {
                ProfileView()
                    .environmentObject(disciplineManager)
            }
            .alert("Color Psychology", isPresented: $showingInfo) {
                Button("Got it", role: .cancel) { }
            } message: {
                Text("""
            ⚫ Grey – A future day, or a past day with no checklist tasks completed.

            ⚪ White – Today, even if no tasks are completed yet; or a past day \
            where some tasks were completed but not all Core tasks.

            🟠 Orange – All Core tasks for that day are complete, \
            but the Add-on completion condition for gold hasn’t been met.

            🟡 Golden – All Core tasks and all scheduled Add-on tasks for that day are complete.
            """)
                .multilineTextAlignment(.leading)
            }
        }
    }

    private func loadData() {
        guard let active = activeChallenge, !disciplineManager.tasks.isEmpty else { return }
        // Ensure today's log exists and has tasks
        if let today = ChallengeService.getTodayLog(
            for: active,
            in: modelContext,
            masterRoutine: disciplineManager.tasks
        ) {
            if today.tasks.isEmpty {
                today.tasks = disciplineManager.tasks
                try? modelContext.save()
            }
        }
    }
}

// MARK: - Empty State Home Card
struct EmptyHomeChallengeCard: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    var onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 80, height: 80)

                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 38))
                        .foregroundColor(.orange)
                }

                VStack(spacing: 8) {
                    Text("No Active Challenge")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                    Text("Build your daily routine and choose your challenge timeline to ignite your Life Calendar.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.subheadline)
                    Text("Create Challenge & Schedule")
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.orange, Color(red: 1.0, green: 0.75, blue: 0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: Color.orange.opacity(0.4), radius: 8, x: 0, y: 3)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 44)
            .background(isDarkModeEnabled ? Color(white: 0.10) : Color.white)
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        isDarkModeEnabled ? Color.white.opacity(0.08) : Color.orange.opacity(0.2),
                        style: StrokeStyle(lineWidth: 2, dash: [6])
                    )
            )
            .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}
