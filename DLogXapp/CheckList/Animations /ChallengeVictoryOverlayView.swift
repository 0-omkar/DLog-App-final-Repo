//
//  ChallengeVictoryOverlayView.swift
//  DLogXapp
//
//  Created for D-Log App Store Launch.
//

import SwiftUI
import SwiftData
import CoreHaptics

@available(iOS 17.0, *)
struct ChallengeVictoryOverlayView: View {
    let challenge: Challenge
    let onStartNewChallenge: () -> Void

    @State private var appearParticles = false
    @State private var appearCard = false
    @State private var showingTimelapse = false
    @State private var phoenixPulse = false

    // Core Haptics engine
    @State private var engine: CHHapticEngine?
    var body: some View {
        ZStack {
            // Dark Backdrop
            Color.black.opacity(0.92)
                .ignoresSafeArea()

            // Rising Phoenix Particles Across Full Screen
            FullScreenAscensionView()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Victory Scrollable Card
            if appearCard {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // MARK: - Phoenix Crown & Header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color.orange.opacity(0.5), Color.clear],
                                            center: .center,
                                            startRadius: 10,
                                            endRadius: 70
                                        )
                                    )
                                    .frame(width: 140, height: 140)
                                    .scaleEffect(phoenixPulse ? 1.15 : 0.95)
                                    .animation(
                                        .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                                        value: phoenixPulse
                                    )

                                Image("phoenix_logo")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 72, height: 56)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.yellow, Color.orange, Color.red],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .shadow(color: .orange, radius: 14)
                            }

                            Text("YOU HAVE RISEN")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .orange, .yellow],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .tracking(1.5)

                            Text("CHALLENGE CONQUERED • \(challenge.totalDays) DAYS")
                                .font(.caption)
                                .fontWeight(.black)
                                .foregroundColor(.orange)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.orange.opacity(0.2)))
                                .overlay(Capsule().stroke(Color.orange.opacity(0.4), lineWidth: 1))

                            Text("“From untouched ash, compounded daily through fire, you stand fully transformed.”")
                                .font(.subheadline)
                                .italic()
                                .foregroundColor(.white.opacity(0.85))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 20)
                        }
                        .padding(.top, 20)

                        // MARK: - Transformation Stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TRANSFORMATION STATS")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                                .tracking(1.0)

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
                                StatCardView(
                                    icon: "clock",
                                    title: "Total Effort",
                                    value: totalEffortTime,
                                    accentColor: .blue
                                )
                            }
                        }
                        .padding(.horizontal, 16)

                        // MARK: - Consistency Graph
                        if !progressData.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("CONSISTENCY ARCHITECTURE")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                                    .tracking(1.0)
                                    .padding(.horizontal, 16)

                                TransformationGraphView(data: progressData, selectedDate: Date())
                                    .frame(height: 180)
                                    .padding(14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color(white: 0.10))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                    )
                                    .padding(.horizontal, 16)
                            }
                        }

                        // MARK: - Journey Montage Section
                        if !photoNames.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("JOURNEY MONTAGE")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                                    .tracking(1.0)

                                Button {
                                    showingTimelapse = true
                                } label: {
                                    ZStack {
                                        if let lastPath = photoNames.last,
                                           let img = PhotoManager.shared.loadImage(named: lastPath) {
                                            Image(uiImage: img)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(height: 160)
                                                .frame(maxWidth: .infinity)
                                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 18)
                                                        .fill(Color.black.opacity(0.4))
                                                )
                                        }

                                        VStack(spacing: 6) {
                                            Image(systemName: "play.circle.fill")
                                                .font(.system(size: 46))
                                                .foregroundColor(.white)
                                                .shadow(radius: 6)

                                            Text("Play Transformation Time-Lapse")
                                                .font(.subheadline)
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 16)
                        }

                        // MARK: - Start New Challenge Button
                        Button {
                            playCelebrationFeedback()
                            onStartNewChallenge()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "flame.fill")
                                    .font(.headline)

                                Text("START A NEW CHALLENGE")
                                    .font(.headline)
                                    .fontWeight(.black)
                                    .tracking(0.5)
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [Color.yellow, Color.orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .shadow(color: .orange.opacity(0.6), radius: 12, x: 0, y: 4)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    }
                    .padding(.vertical, 16)
                }
                .frame(maxWidth: 520)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color(white: 0.08).opacity(0.96))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.orange.opacity(0.6),
                                    Color.yellow.opacity(0.3),
                                    Color.white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 32)
                .transition(.asymmetric(insertion: .scale(scale: 0.85).combined(with: .opacity), removal: .opacity))
            }
        }
        .onAppear {
            prepareHaptics()
            phoenixPulse = true

            withAnimation(.easeIn(duration: 0.6)) {
                appearParticles = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.78)) {
                    appearCard = true
                }
                playAscensionHaptic()
            }
        }
        .fullScreenCover(isPresented: $showingTimelapse) {
            TimeLapsePlayerView(imageNames: photoNames)
        }
    }
}

// MARK: - Core Haptics Logic Extension
@available(iOS 17.0, *)
private extension ChallengeVictoryOverlayView {
    func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            print("Failed to start engine: \(error.localizedDescription)")
        }
    }

    func playAscensionHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
            ],
            relativeTime: 0,
            duration: 1.5
        )
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Haptic error: \(error.localizedDescription)")
        }
    }

    func playCelebrationFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Challenge Computed Properties Extension
@available(iOS 17.0, *)
private extension ChallengeVictoryOverlayView {
    var sortedLogs: [DailyLog] {
        challenge.logs.sorted(by: { $0.dayNumber < $1.dayNumber })
    }

    var burnedDays: Int {
        sortedLogs.filter { $0.state == .flame }.count
    }

    var goldenDays: Int {
        sortedLogs.filter { $0.state == .plasma }.count
    }

    var totalEffortTime: String {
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

    var photoNames: [String] {
        sortedLogs.compactMap { $0.photoFileName }
    }

    var progressData: [DailyProgress] {
        sortedLogs.map { log in
            let tasks = log.tasks.filter { $0.status == .flame || $0.isRepaid }.count
            return DailyProgress(date: log.date, tasksCompleted: tasks)
        }
    }
}
