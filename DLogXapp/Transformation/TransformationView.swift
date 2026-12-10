import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct TransformationView: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var showingInfoAlert = false
    @State private var showingTimeLapse = false
    @State private var showingSetUp = false

    @EnvironmentObject private var disciplineManager: DisciplineManager
    @Environment(\.modelContext) private var modelContext
    @Query private var challenges: [Challenge]
    @Query(sort: \DailyLog.dayNumber) private var dailyLogs: [DailyLog]

    private var activeChallenge: Challenge? {
        challenges.first(where: { !$0.isCompleted })
    }

    private var hasActiveChallenge: Bool {
        activeChallenge != nil && !disciplineManager.tasks.isEmpty
    }

    private var activeLogs: [DailyLog] {
        if let logs = activeChallenge?.logs, !logs.isEmpty {
            return logs.sorted(by: { $0.dayNumber < $1.dayNumber })
        }
        return dailyLogs
    }

    var imageNames: [String] {
        activeLogs.compactMap { $0.photoFileName }
    }

    var currentData: [DailyProgress] {
        activeLogs.map { log in
            let tasks = log.tasks.filter { $0.status == .flame || $0.isRepaid }.count
            return DailyProgress(date: log.date, tasksCompleted: tasks)
        }
    }

    var burnedDays: Int { activeLogs.filter { $0.state == .flame }.count }
    var goldenDays: Int { activeLogs.filter { $0.state == .plasma }.count }
    var totalEffortTime: String {
        let totalSeconds = Int(activeLogs.reduce(0) { $0 + $1.totalDurationSeconds })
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

    var body: some View {
        NavigationStack {
            ZStack {
                (isDarkModeEnabled ? Color.black : Color(white: 0.98)).ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    if hasActiveChallenge {
                        VStack(spacing: 30) {

                            VStack(alignment: .leading, spacing: 0) {
                                textLabel(text: "Consistency leaves a shape.")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)

                            VStack(alignment: .leading, spacing: 4) {
                                if let goalTitle = disciplineManager.goalTitle, !goalTitle.isEmpty {
                                    Text(goalTitle.uppercased())
                                        .font(.title3)
                                        .fontWeight(.black)
                                        .foregroundColor(.orange)
                                }

                                TransformationGraphView(data: currentData, selectedDate: Date())
                                    .frame(height: 260)
                            }
                            .padding(.horizontal, 24)

                            HStack(spacing: 12) {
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
                                StatCardView(
                                    icon: "clock",
                                    title: "Total Time",
                                    value: totalEffortTime,
                                    accentColor: .blue
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 24)

                            VStack(alignment: .leading, spacing: 12) {
                                Text("Your Journey")
                                    .font(.headline)
                                    .foregroundColor(isDarkModeEnabled ? .white : .black)

                                Button {
                                    if !imageNames.isEmpty {
                                        showingTimeLapse = true
                                    }
                                } label: {
                                    ZStack {
                                        if let lastPath = imageNames.last,
                                           let loadedImg = PhotoManager.shared.loadImage(named: lastPath) {
                                            Image(uiImage: loadedImg)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(height: 180)
                                                .frame(maxWidth: .infinity)
                                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .fill(Color.black.opacity(0.4))
                                                )
                                        } else {
                                            Rectangle()
                                                .fill(Color.white.opacity(0.06))
                                                .frame(height: 180)
                                                .frame(maxWidth: .infinity)
                                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                                )
                                        }

                                        VStack(spacing: 8) {
                                            Image(
                                                systemName: imageNames.isEmpty
                                                    ? "photo.badge.plus"
                                                    : "play.circle.fill"
                                            )
                                                .font(.system(size: 48))
                                                .foregroundColor(imageNames.isEmpty ? .gray : .white)
                                                .shadow(radius: 4)

                                            Text(
                                                imageNames.isEmpty
                                                    ? "Add Daily Photos on Home Screen"
                                                    : "Play Journey Montage"
                                            )
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                                .foregroundColor(imageNames.isEmpty ? .gray : .white)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(imageNames.isEmpty)
                            }
                            .padding(.horizontal, 24)

                            TransformationPhotoStripView(imagePaths: imageNames)
                                .padding(.horizontal, 24)
                                .padding(.bottom, 40)
                        }
                    } else {
                        VStack(spacing: 30) {
                            VStack(alignment: .leading, spacing: 0) {
                                textLabel(text: "Consistency leaves a shape.")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)

                            EmptyTransformationCard {
                                showingSetUp = true
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 10)
                        }
                    }
                }
            }
            .navigationTitle("Transformation")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showingInfoAlert = true } label: {
                        Image(systemName: "info.circle").fontWeight(.bold)
                    }.tint(.orange)
                }
            }
            .alert("Transformation", isPresented: $showingInfoAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(
                    "Your daily discipline maps your transformation. "
                    + "The longer the peak, the greater the consistency."
                )
            }
            .sheet(isPresented: $showingSetUp) {
                SetUpSheet()
            }
            .fullScreenCover(isPresented: $showingTimeLapse) {
                TimeLapsePlayerView(imageNames: imageNames)
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
    }

    private func textLabel(text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(isDarkModeEnabled ? .white.opacity(0.85) : .black.opacity(0.85))
    }
}

// MARK: - Beautiful Reusable Stat Card Component
@available(iOS 17.0, *)
struct StatCardView: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    let icon: String
    var title: String
    var value: String
    var accentColor: Color

    var body: some View {
        VStack(alignment: .center, spacing: 14) {
            Image(systemName: icon)
                .foregroundStyle(accentColor)
                .font(.title3)
                .padding(10)
                .background(Circle().fill(accentColor.opacity(0.15)))
                .overlay(Circle().stroke(accentColor.opacity(0.3), lineWidth: 1))

            VStack(alignment: .center, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(isDarkModeEnabled ? .white : .black)
                    .minimumScaleFactor(0.8)

                Text(title)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isDarkModeEnabled ? Color(UIColor.systemGray6).opacity(0.08) : Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isDarkModeEnabled ? Color.white.opacity(0.1) : Color.orange.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Empty State Transformation Card
struct EmptyTransformationCard: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    var onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 80, height: 80)

                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 38))
                        .foregroundColor(.orange)
                }

                VStack(spacing: 8) {
                    Text("No Active Challenge")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                    Text("Start a challenge or daily schedule to map your consistency graph and photo transformation.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.subheadline)
                    Text("Start Challenge")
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
