import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var disciplineManager: DisciplineManager
    @Query private var challenges: [Challenge]

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var showingOnboarding: Bool = false
    @State private var pendingOpenSetUp: Bool = false
    @State private var selectedTab: Int = 0
    @State private var completedChallengeToShow: Challenge?

    private var activeChallenge: Challenge? {
        challenges.first(where: { !$0.isCompleted })
    }

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                    .tag(0)

                ChecklistView()
                    .tabItem {
                        Label("Checklist", systemImage: "checkmark.circle.fill")
                    }
                    .tag(1)

                TransformationView()
                    .tabItem {
                        Label("Transform", systemImage: "chart.line.uptrend.xyaxis")
                    }
                    .tag(2)
            }
            .tint(.orange)

            // Full-App Phoenix Rising Ceremony & Victory Overlay across all tabs
            if let challenge = completedChallengeToShow {
                ChallengeVictoryOverlayView(challenge: challenge) {
                    ChallengeService.completeCurrentAndStartNew(
                        current: challenge,
                        in: modelContext,
                        disciplineManager: disciplineManager
                    )
                    withAnimation(.easeInOut(duration: 0.5)) {
                        completedChallengeToShow = nil
                    }
                }
                .zIndex(100)
                .transition(.opacity)
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
        .fullScreenCover(
            isPresented: $showingOnboarding,
            onDismiss: {
                if pendingOpenSetUp {
                    pendingOpenSetUp = false
                    selectedTab = 0
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        NotificationCenter.default.post(name: NSNotification.Name("OpenChallengeSetUp"), object: nil)
                    }
                }
            },
            content: {
                OnboardingView { buildFirstChallenge in
                    hasCompletedOnboarding = true
                    pendingOpenSetUp = buildFirstChallenge
                    showingOnboarding = false
                }
            }
        )
        .onAppear {
            NotificationManager.shared.requestPermission()
            if !hasCompletedOnboarding {
                showingOnboarding = true
            }
            checkCompletion()
        }
        .onChange(of: hasCompletedOnboarding) { _, newValue in
            if !newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showingOnboarding = true
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerChallengeCompletion"))) { _ in
            if let active = activeChallenge {
                withAnimation {
                    completedChallengeToShow = active
                }
            }
        }
    }

    private func checkCompletion() {
        if let active = activeChallenge, ChallengeService.isChallengeComplete(challenge: active) {
            withAnimation {
                completedChallengeToShow = active
            }
        }
    }
}
