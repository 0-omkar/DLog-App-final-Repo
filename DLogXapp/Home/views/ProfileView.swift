//
//  ProfileView.swift
//  DLogXapp
//

// swiftlint:disable file_length

import SwiftUI
import SwiftData
import TipKit

@available(iOS 17.0, *)
struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var disciplineManager: DisciplineManager

    @Query private var allChallenges: [Challenge]
    @Query private var allDailyLogs: [DailyLog]

    @AppStorage("user_profile_name") private var userName: String = ""
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    @State private var showingSetUpSheet = false
    @State private var showingManageTasksSheet = false
    @State private var showingEditNameAlert = false
    @State private var tempName = ""
    @State private var showingDeleteAlert = false
    @State private var showingOnboardingStory = false

    var displayName: String {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Athlete" : trimmed
    }

    var initials: String {
        let parts = displayName.components(separatedBy: " ")
        if parts.count >= 2, let first = parts.first?.first, let last = parts.last?.first {
            return "\(first)\(last)".uppercased()
        } else if let first = parts.first?.first {
            return "\(first)".uppercased()
        }
        return "D"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (isDarkModeEnabled ? Color.black : Color(white: 0.96)).ignoresSafeArea()

                List {
                    userNameCardSection
                    appearanceSection
                    challengeSettingsSection
                    challengeHistorySection
                    aboutSection
                    colorSchemeSection
                    privacySection
                    deleteDataSection
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                    .fontWeight(.bold)
                }
            }
            .sheet(isPresented: $showingSetUpSheet) {
                SetUpSheet()
            }
            .sheet(isPresented: $showingManageTasksSheet) {
                ManageTasksSheet(tasks: $disciplineManager.tasks)
            }
            .fullScreenCover(isPresented: $showingOnboardingStory) {
                OnboardingView(isReviewMode: true) { _ in
                    showingOnboardingStory = false
                }
            }
            .alert("Edit Name", isPresented: $showingEditNameAlert) {
                TextField("Your Name", text: $tempName)
                Button("Cancel", role: .cancel) { }
                Button("Save") {
                    let trimmed = tempName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        userName = trimmed
                    }
                }
            } message: {
                Text("Enter the name you'd like to use in D-Log.")
            }
            .alert("Delete All Data", isPresented: $showingDeleteAlert) {
                Button("Delete Everything", role: .destructive) {
                    executeDeleteAllData()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(
                    "Are you sure you want to permanently delete all challenges, daily logs, "
                    + "and habit records? This action cannot be undone."
                )
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
    }
}

// MARK: - ProfileView Subviews & Actions
@available(iOS 17.0, *)
private extension ProfileView {
    var userNameCardSection: some View {
        Section {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.orange, Color.red.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                        .shadow(color: .orange.opacity(0.4), radius: 8, x: 0, y: 4)

                    Text(initials)
                        .font(.title2)
                        .fontWeight(.black)
                        .foregroundColor(.white)
                }

                HStack(spacing: 8) {
                    Text(displayName)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                    Button {
                        tempName = userName
                        showingEditNameAlert = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 8)
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var appearanceSection: some View {
        Section("Appearance") {
            Toggle(isOn: $isDarkModeEnabled) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dark Mode")
                            .foregroundColor(isDarkModeEnabled ? .white : .black)
                            .fontWeight(.medium)
                        Text(isDarkModeEnabled ? "Onyx & Ember (Dark)" : "White & Orange (Light)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                } icon: {
                    Image(systemName: isDarkModeEnabled ? "moon.stars.fill" : "sun.max.fill")
                        .foregroundColor(.orange)
                }
            }
            .tint(.orange)
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var challengeSettingsSection: some View {
        Section("Challenge Settings") {
            Button {
                showingSetUpSheet = true
            } label: {
                HStack {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Challenge Setup")
                                .foregroundColor(isDarkModeEnabled ? .white : .black)
                                .fontWeight(.medium)
                            Text(disciplineManager.goalTitle ?? "120 Days Discipline")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    } icon: {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(.orange)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Button {
                showingManageTasksSheet = true
            } label: {
                HStack {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Manage Daily Tasks")
                                .foregroundColor(isDarkModeEnabled ? .white : .black)
                                .fontWeight(.medium)
                            Text("\(disciplineManager.tasks.count) scheduled habits")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    } icon: {
                        Image(systemName: "checklist")
                            .foregroundColor(.orange)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var challengeHistorySection: some View {
        Section("Challenge History") {
            NavigationLink {
                PastChallengesView()
            } label: {
                Label {
                    Text("Past Challenges")
                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                        .fontWeight(.medium)
                } icon: {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundColor(.orange)
                }
            }
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var aboutSection: some View {
        Section("About D-Log") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    Image("phoenix_logo")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 34)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.orange, Color.yellow],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .orange.opacity(0.5), radius: 6)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 0) {
                            Text("D")
                                .foregroundColor(.orange)
                            Text("-Log")
                                .foregroundColor(isDarkModeEnabled ? .white : .black)
                        }
                        .font(.title3)
                        .fontWeight(.black)

                        Text("Rise from the Ashes • v1.0")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 4)

                VStack(alignment: .leading, spacing: 6) {
                    Text(
                        "1. Born from the ancient myth of the Phoenix, "
                        + "D-Log turns daily friction into fire."
                    )
                    Text("2. Every discipline conquered transforms untouched ash into an enduring flame.")
                    Text(
                        "3. As you show up day after day, "
                        + "your progress grid reflects your inner evolution."
                    )
                    Text(
                        "4. Over 120 days, tiny daily wins compound "
                        + "into unbreakable mental and physical mastery."
                    )
                    Text("5. You don't just complete the challenge — you rise transformed from it.")
                }
                .font(.footnote)
                .lineSpacing(3)
                .foregroundColor(isDarkModeEnabled ? .white.opacity(0.85) : .black.opacity(0.85))

                Divider()
                    .background(isDarkModeEnabled ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                    .padding(.vertical, 4)

                Button {
                    showingOnboardingStory = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "book.pages.fill")
                        Text("Review App Story Cards")
                            .fontWeight(.semibold)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .font(.footnote)
                    .foregroundColor(.orange)
                }
            }
            .padding(.vertical, 6)
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var colorSchemeSection: some View {
        Section("Color Scheme & Meaning") {
            VStack(alignment: .leading, spacing: 14) {
                stateRow(
                    color: Color.gray.opacity(0.5),
                    label: "Grey",
                    description: "A future day, or a past day with no checklist tasks completed."
                )
                Divider()
                    .background(isDarkModeEnabled ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                stateRow(
                    color: .white,
                    label: "White",
                    description: "Today, even if no tasks are completed yet; "
                        + "or a past day where some tasks were completed but not all Core tasks."
                )
                Divider()
                    .background(isDarkModeEnabled ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                stateRow(
                    color: .orange,
                    label: "Orange",
                    description: "All Core tasks for that day are complete, "
                        + "but the Add-on completion condition for gold hasn’t been met."
                )
                Divider()
                    .background(isDarkModeEnabled ? Color.white.opacity(0.1) : Color.black.opacity(0.08))
                stateRow(
                    color: Color(red: 1.0, green: 0.84, blue: 0.0),
                    label: "Golden",
                    description: "All Core tasks and all scheduled Add-on tasks for that day are complete."
                )
            }
            .padding(.vertical, 6)
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var privacySection: some View {
        Section("Privacy") {
            NavigationLink {
                PrivacyPolicyView()
            } label: {
                Label {
                    Text("Privacy Policy")
                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                        .fontWeight(.medium)
                } icon: {
                    Image(systemName: "lock.shield.fill")
                        .foregroundColor(.green)
                }
            }
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    var deleteDataSection: some View {
        Section {
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                HStack {
                    Spacer()
                    Text("Delete All Data")
                        .fontWeight(.semibold)
                    Spacer()
                }
            }
        } footer: {
            Text("All challenge progress, checklist records, and photos are stored strictly on this device.")
                .font(.caption2)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
    }

    func executeDeleteAllData() {
        // 1. Delete SwiftData models
        for challenge in allChallenges {
            modelContext.delete(challenge)
        }
        for log in allDailyLogs {
            modelContext.delete(log)
        }
        try? modelContext.save()

        // 2. Delete all photo files from disk
        PhotoManager.shared.deleteAllPhotos()

        // 3. Clear in-memory photo cache on IdentityCardView
        NotificationCenter.default.post(name: NSNotification.Name("ResetIdentityCardPhoto"), object: nil)

        // 4. Cancel Live Activities and pending notifications
        LiveActivityManager.shared.endActivity(completed: false)
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // 5. Reset discipline manager & user defaults
        disciplineManager.tasks = []
        disciplineManager.goalTitle = nil
        disciplineManager.goalStartDate = nil
        disciplineManager.goalEndDate = nil

        UserDefaults.standard.removeObject(forKey: "checklistTasks")
        UserDefaults.standard.removeObject(forKey: "goalTitle")
        UserDefaults.standard.removeObject(forKey: "goalStartDate")
        UserDefaults.standard.removeObject(forKey: "goalEndDate")
        UserDefaults.standard.removeObject(forKey: "lastChecklistDate")
        UserDefaults.standard.removeObject(forKey: "user_profile_name")
        userName = ""

        try? Tips.resetDatastore()
        hasCompletedOnboarding = false
        dismiss()
    }

    @ViewBuilder
    func stateRow(color: Color, label: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .overlay(
                    Circle()
                        .stroke(
                            isDarkModeEnabled ? Color.clear : (color == .white ? Color.gray.opacity(0.4) : Color.clear),
                            lineWidth: 1
                        )
                )
                .padding(.top, 3)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(isDarkModeEnabled ? .white : .black)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Past Challenges Screen
@available(iOS 17.0, *)
struct PastChallengesView: View {
    @Query(filter: #Predicate<Challenge> { $0.isCompleted }, sort: \Challenge.startDate, order: .reverse)
    private var pastChallenges: [Challenge]
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    var body: some View {
        ZStack {
            (isDarkModeEnabled ? Color.black : Color(white: 0.97)).ignoresSafeArea()

            if pastChallenges.isEmpty {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
                            .frame(width: 90, height: 90)
                            .shadow(
                                color: isDarkModeEnabled ? Color.clear : Color.black.opacity(0.04),
                                radius: 6,
                                x: 0,
                                y: 2
                            )

                        Image(systemName: "trophy")
                            .font(.system(size: 40))
                            .foregroundColor(.orange.opacity(0.8))
                    }

                    Text("No Past Challenges")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                    Text(
                        "When you complete your 120-day journey, its summary, consistency rate, "
                        + "and photo transformation reel will be preserved here."
                    )
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }
                .padding(.bottom, 60)
            } else {
                List {
                    ForEach(pastChallenges) { challenge in
                        NavigationLink {
                            PastChallengeDetailView(challenge: challenge)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(challenge.title.uppercased())
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(isDarkModeEnabled ? .white : .black)
                                    Spacer()
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundColor(.orange)
                                }

                                Text("\(formatDate(challenge.startDate)) – \(formatDate(challenge.endDate))")
                                    .font(.caption)
                                    .foregroundColor(.gray)

                                HStack(spacing: 12) {
                                    Label(
                                        "\(challenge.logs.filter { $0.state == .flame }.count) Burned",
                                        systemImage: "flame.fill"
                                    )
                                    .font(.caption2)
                                    .foregroundColor(.orange)

                                    Label(
                                        "\(challenge.logs.filter { $0.state == .plasma }.count) Golden",
                                        systemImage: "circle.fill"
                                    )
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                                }
                                .padding(.top, 2)
                            }
                            .padding(.vertical, 6)
                        }
                        .listRowBackground(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Past Challenge Detail Inspection View
@available(iOS 17.0, *)
struct PastChallengeDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let challenge: Challenge
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    @State private var showingDeleteAlert = false
    @State private var showingTimeLapse = false

    private var sortedLogs: [DailyLog] {
        challenge.logs.sorted(by: { $0.dayNumber < $1.dayNumber })
    }

    private var burnedDays: Int { sortedLogs.filter { $0.state == .flame }.count }
    private var goldenDays: Int { sortedLogs.filter { $0.state == .plasma }.count }
    private var totalEffortTime: String {
        let totalSeconds = Int(sortedLogs.reduce(0) { $0 + $1.totalDurationSeconds })
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else if totalSeconds > 0 {
            return "\(totalSeconds)s"
        }
        return "0h"
    }

    private var imageNames: [String] {
        sortedLogs.compactMap { $0.photoFileName }
    }

    private var progressData: [DailyProgress] {
        sortedLogs.map { log in
            let tasks = log.tasks.filter { $0.status == .flame || $0.isRepaid }.count
            return DailyProgress(date: log.date, tasksCompleted: tasks)
        }
    }

    var body: some View {
        ZStack {
            (isDarkModeEnabled ? Color.black : Color(white: 0.97)).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Header Card
                    VStack(alignment: .leading, spacing: 6) {
                        Text(challenge.title.uppercased())
                            .font(.title2)
                            .fontWeight(.black)
                            .foregroundColor(isDarkModeEnabled ? .white : .black)

                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.orange)
                            Text("Completed on \(formattedCompletedDate)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                    // 120-Day Sealed Grid
                    VStack(alignment: .leading, spacing: 10) {
                        Text("COMPLETED LIFE GRID")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 20)

                        FitnessLifeGridView(cells: sortedLogs, isArchived: true)
                            .padding(.horizontal, 20)

                        Text("Tap any dot to inspect that day's sealed record")
                            .font(.caption2)
                            .foregroundColor(.gray)
                            .padding(.horizontal, 20)
                    }

                    // Stats
                    HStack(spacing: 10) {
                        StatCardView(
                            icon: "flame.fill",
                            title: "Burned Days",
                            value: "\(burnedDays)",
                            accentColor: .orange
                        )
                        StatCardView(
                            icon: "circle.fill",
                            title: "Golden Days",
                            value: "\(goldenDays)",
                            accentColor: .yellow
                        )
                        StatCardView(icon: "clock", title: "Total Time", value: totalEffortTime, accentColor: .blue)
                    }
                    .padding(.horizontal, 20)

                    // Transformation Graph
                    if !progressData.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("CONSISTENCY ARCHITECTURE")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                                .padding(.horizontal, 20)

                            TransformationGraphView(data: progressData, selectedDate: challenge.endDate)
                                .frame(height: 240)
                                .padding(.horizontal, 20)
                        }
                    }

                    // Journey Montage
                    if !imageNames.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("JOURNEY MONTAGE")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                                .padding(.horizontal, 20)

                            Button {
                                showingTimeLapse = true
                            } label: {
                                ZStack {
                                    if let lastPath = imageNames.last,
                                       let img = PhotoManager.shared.loadImage(named: lastPath) {
                                        Image(uiImage: img)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(height: 180)
                                            .frame(maxWidth: .infinity)
                                            .clipShape(RoundedRectangle(cornerRadius: 16))
                                            .overlay(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.4)))
                                    }

                                    VStack(spacing: 8) {
                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white)
                                            .shadow(radius: 4)

                                        Text("Play Journey Time-Lapse")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 20)
                        }
                    }

                    // Delete Challenge Button
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        HStack {
                            Spacer()
                            Image(systemName: "trash")
                            Text("Delete Challenge")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .foregroundColor(.red)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.red.opacity(0.12)))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.red.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle(challenge.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Challenge", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                modelContext.delete(challenge)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(
                "Are you sure you want to delete '\(challenge.title)'? "
                + "All daily records, checklist history, and linked data will be permanently deleted."
            )
        }
        .fullScreenCover(isPresented: $showingTimeLapse) {
            TimeLapsePlayerView(imageNames: imageNames)
        }
    }

    private var formattedCompletedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: challenge.completedAt ?? challenge.endDate)
    }
}

// MARK: - Privacy Policy Screen
struct PrivacyPolicyView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("D-Log Privacy Commitment")
                            .font(.title2)
                            .fontWeight(.black)
                            .foregroundColor(.white)

                        Text("Zero Cloud Tracking • 100% On-Device")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    }
                    .padding(.bottom, 6)

                    privacyPoint(
                        icon: "lock.shield.fill",
                        title: "1. Complete On-Device Storage",
                        description: "Your daily check-in history, mission logs, reflection notes, "
                            + "and habit configurations are stored locally on your device via SwiftData and "
                            + "UserDefaults. No data is sent to external servers."
                    )

                    privacyPoint(
                        icon: "camera.fill",
                        title: "2. Camera & Photo Library Access",
                        description: "D-Log uses the camera and Photos library only when you explicitly capture "
                            + "or select a daily progress photo. Photos stay strictly in your device's sandbox "
                            + "and your personal 'DLog Transformations' album."
                    )

                    privacyPoint(
                        icon: "bell.fill",
                        title: "3. Local Notifications & Live Activities",
                        description: "Mission reminders and Live Activity countdowns are scheduled strictly locally "
                            + "through Apple's UserNotifications and ActivityKit. We do not use remote push tokens "
                            + "or track user behaviors."
                    )

                    privacyPoint(
                        icon: "hand.raised.fill",
                        title: "4. No Analytics or Third-Party SDKs",
                        description: "D-Log does not contain any third-party advertising SDKs, tracking frameworks, "
                            + "or behavioral telemetry. Your discipline journey is entirely private to you."
                    )
                }
                .padding(24)
            }
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func privacyPoint(icon: String, title: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(.orange)
                    .font(.headline)

                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }

            Text(description)
                .font(.footnote)
                .foregroundColor(.gray)
                .lineSpacing(4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.10)))
    }
}

// swiftlint:enable file_length
