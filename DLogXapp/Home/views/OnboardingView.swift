//
//  OnboardingView.swift
//  DLogXapp
//
//  Created for D-Log App Store Launch.
//

// swiftlint:disable file_length

import SwiftUI

@available(iOS 17.0, *)
struct OnboardingView: View {
    var isReviewMode: Bool = false
    var onComplete: (Bool) -> Void

    @State private var currentTab: Int = 0
    @State private var enteredName: String = ""
    @AppStorage("user_profile_name") private var storedUserName: String = ""
    @Namespace private var animationNamespace

    private var totalSteps: Int {
        isReviewMode ? cards.count : cards.count + 1
    }

    private let cards: [OnboardingCardItem] = [
        OnboardingCardItem(
            id: 0,
            badge: "IDENTITY",
            title: "D-Log grows with you",
            description: "This is your record of showing up. D-Log helps you build discipline, "
                + "track consistency, and see who you’re becoming—one day at a time.",
            iconName: "phoenix",
            accentColor: .orange
        ),
        OnboardingCardItem(
            id: 1,
            badge: "LIFE CALENDAR",
            title: "Your life, one day at a time",
            description: "Each square on your Life Calendar is a day you lived. "
                + "What you do today becomes part of the person you’re building.",
            iconName: "calendar",
            accentColor: Color(red: 1.0, green: 0.84, blue: 0.0)
        ),
        OnboardingCardItem(
            id: 2,
            badge: "MOMENTUM",
            title: "Consistency beats motivation",
            description: "Motivation comes and goes. Small actions, repeated, create lasting change. "
                + "Wake up 1% better. Keep going.",
            iconName: "trending",
            accentColor: .orange
        ),
        OnboardingCardItem(
            id: 3,
            badge: "RESILIENCE",
            title: "Rise again",
            description: "Even after your hardest days, you can begin again. "
                + "Like the phoenix, your strength is in returning—not in never falling.",
            iconName: "flame",
            accentColor: .orange
        ),
        OnboardingCardItem(
            id: 4,
            badge: "THE MEASURE",
            title: "You vs. you",
            description: "The mirror is your measure. No comparison, no waiting for the perfect mood. "
                + "When it’s time, start. Do the next thing.",
            iconName: "mirror",
            accentColor: .white
        ),
        OnboardingCardItem(
            id: 5,
            badge: "DAILY HABIT",
            title: "Learn, then live it",
            description: "A little learning each day can become a lasting habit. "
                + "Notice what you learn, put it into practice, and watch your progress take shape.",
            iconName: "learn",
            accentColor: Color(red: 1.0, green: 0.84, blue: 0.0)
        )
    ]

    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()

            // Subtle ambient warm glow in upper background
            RadialGradient(
                colors: [Color.orange.opacity(0.18), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 360
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header: Segmented Progress Bar + Skip Intro
                HStack(alignment: .center) {
                    HStack(spacing: 6) {
                        ForEach(0..<totalSteps, id: \.self) { index in
                            Capsule()
                                .fill(
                                    index == currentTab
                                        ? Color.orange
                                        : (index < currentTab ? Color.orange.opacity(0.6) : Color.white.opacity(0.2))
                                )
                                .frame(width: index == currentTab ? 28 : 10, height: 4)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentTab)
                        }
                    }
                    Spacer()

                    if !isReviewMode && currentTab < cards.count {
                        Button {
                            triggerHaptic()
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentTab = cards.count
                            }
                        } label: {
                            Text("Skip intro")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 8)

                // Swipeable Card Carousel
                TabView(selection: $currentTab) {
                    ForEach(cards) { card in
                        cardView(for: card)
                            .tag(card.id)
                    }

                    if !isReviewMode {
                        nameInputCardView
                            .tag(cards.count)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Bottom Actions & Privacy Note
                bottomActionSection
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

// MARK: - Onboarding Subviews & Graphics
@available(iOS 17.0, *)
private extension OnboardingView {
    var bottomActionSection: some View {
        VStack(spacing: 14) {
            if currentTab < cards.count - 1 {
                // Cards 0 to 4: Continue Button only
                Button {
                    triggerHaptic()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        currentTab += 1
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text("Continue")
                            .font(.headline)
                            .fontWeight(.bold)
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            } else if currentTab == cards.count - 1 {
                // Card 5 (Last Story Card)
                if isReviewMode {
                    Button {
                        triggerHaptic()
                        onComplete(false)
                    } label: {
                        HStack(spacing: 8) {
                            Text("End")
                                .font(.headline)
                                .fontWeight(.black)
                            Image(systemName: "checkmark")
                                .font(.subheadline.weight(.bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [Color.orange, Color(red: 1.0, green: 0.75, blue: 0.1)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: Color.orange.opacity(0.5), radius: 12, x: 0, y: 4)
                    }
                } else {
                    Button {
                        triggerHaptic()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            currentTab = cards.count
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text("Continue")
                                .font(.headline)
                                .fontWeight(.bold)
                            Image(systemName: "arrow.right")
                                .font(.subheadline.weight(.bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            } else {
                // Card 6: Name Input Step
                let canSubmit = !enteredName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                Button {
                    triggerHaptic()
                    let trimmed = enteredName.trimmingCharacters(in: .whitespacesAndNewlines)
                    storedUserName = trimmed
                    UserDefaults.standard.set(trimmed, forKey: "user_profile_name")
                    onComplete(true)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "flame.fill")
                            .font(.headline)
                        Text("Build my first challenge")
                            .font(.headline)
                            .fontWeight(.black)
                    }
                    .foregroundColor(canSubmit ? .black : .white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        canSubmit
                            ? LinearGradient(
                                colors: [Color.orange, Color(red: 1.0, green: 0.75, blue: 0.1)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(
                                colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: canSubmit ? Color.orange.opacity(0.5) : Color.clear, radius: 12, x: 0, y: 4)
                }
                .disabled(!canSubmit)
            }

            // Privacy Note
            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .font(.caption)
                    .foregroundColor(.orange.opacity(0.8))

                Text("No account. Your progress stays on your device.")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.55))
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    @ViewBuilder
    func cardView(for card: OnboardingCardItem) -> some View {
        VStack(spacing: 16) {
            Spacer(minLength: 8)

            featureGraphic(for: card)
                .frame(height: 180)

            VStack(spacing: 10) {
                Text(card.badge)
                    .font(.caption)
                    .fontWeight(.black)
                    .tracking(2.0)
                    .foregroundColor(card.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(card.accentColor.opacity(0.12)))

                Text(card.title)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .padding(.horizontal, 8)

                Text(card.description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 16)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 12)
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    func featureGraphic(for card: OnboardingCardItem) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(white: 0.10).opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.15), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.black.opacity(0.4), radius: 16)

            switch card.id {
            case 0: phoenixGraphic
            case 1: lifeGridGraphic
            case 2: compoundingGraphic
            case 3: flameGraphic
            case 4: mirrorGraphic
            default: wisdomGraphic
            }
        }
        .padding(.horizontal, 24)
    }

    var phoenixGraphic: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(RadialGradient(
                        colors: [Color.orange.opacity(0.35), Color.clear],
                        center: .center, startRadius: 10, endRadius: 70
                    ))
                    .frame(width: 140, height: 140)

                Image("phoenix_logo")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 86, height: 86)
                    .foregroundStyle(
                        LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .orange.opacity(0.6), radius: 10)
            }

            Text("PHOENIX DISCIPLINE")
                .font(.caption2)
                .fontWeight(.heavy)
                .tracking(1.5)
                .foregroundColor(.orange)
        }
    }

    var lifeGridGraphic: some View {
        VStack(spacing: 16) {
            Text("LIFE CALENDAR")
                .font(.caption2)
                .fontWeight(.heavy)
                .tracking(1.5)
                .foregroundColor(.gray)

            HStack(spacing: 10) {
                miniGridDot(day: 1, color: .orange, textColor: .white)
                miniGridDot(day: 2, color: .orange, textColor: .white)
                miniGridDot(day: 3, color: Color(red: 1.0, green: 0.84, blue: 0.0), textColor: .black)
                miniGridDot(day: 4, color: .white, textColor: .black, isToday: true)
                miniGridDot(day: 5, color: Color.gray.opacity(0.3), textColor: .white.opacity(0.4))
                miniGridDot(day: 6, color: Color.gray.opacity(0.3), textColor: .white.opacity(0.4))
                miniGridDot(day: 7, color: Color.gray.opacity(0.3), textColor: .white.opacity(0.4))
            }

            HStack(spacing: 8) {
                legendPill(color: Color.gray.opacity(0.4), label: "Grey")
                legendPill(color: .white, label: "White")
                legendPill(color: .orange, label: "Flame")
                legendPill(color: Color(red: 1.0, green: 0.84, blue: 0.0), label: "Gold")
            }
            .padding(.top, 4)
        }
    }

    var compoundingGraphic: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                Text("+1% EVERY SINGLE DAY")
                    .font(.caption2)
                    .fontWeight(.black)
                    .tracking(1.2)
                    .foregroundColor(.orange)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(white: 0.07))
                    .frame(height: 90)

                HStack(alignment: .bottom, spacing: 14) {
                    compoundingBar(height: 24, label: "Start", color: .gray.opacity(0.4))
                    compoundingBar(height: 38, label: "Day 30", color: .orange.opacity(0.6))
                    compoundingBar(height: 58, label: "Day 60", color: .orange)
                    compoundingBar(height: 82, label: "Day 120", color: Color(red: 1.0, green: 0.84, blue: 0.0))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .padding(.horizontal, 20)
        }
    }

    var flameGraphic: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 100, height: 100)

                Circle()
                    .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                    .frame(width: 80, height: 80)

                Image(systemName: "flame.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .orange.opacity(0.8), radius: 10)
            }

            Text("BEGIN AGAIN WITH FIRE")
                .font(.caption2)
                .fontWeight(.black)
                .tracking(1.2)
                .foregroundColor(.white.opacity(0.8))
        }
    }

    var mirrorGraphic: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.2), lineWidth: 2)
                    .frame(width: 130, height: 100)
                    .overlay(
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 38, weight: .light))
                            .foregroundColor(.white.opacity(0.85))
                    )
            }

            Text("NO COMPARISON • JUST PROOF")
                .font(.caption2)
                .fontWeight(.heavy)
                .tracking(1.2)
                .foregroundColor(.orange)
        }
    }

    var wisdomGraphic: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(RadialGradient(
                        colors: [Color.yellow.opacity(0.25), Color.clear],
                        center: .center, startRadius: 5, endRadius: 40
                    ))
                    .frame(width: 58, height: 58)

                Image(systemName: "quote.opening")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.84, blue: 0.0), Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.orange.opacity(0.4), radius: 6)
            }

            VStack(spacing: 8) {
                Text("“A small lesson practiced becomes character.”")
                    .font(.system(size: 15, weight: .medium, design: .serif))
                    .italic()
                    .foregroundColor(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Text("ACTION BECOMES IDENTITY")
                    .font(.system(size: 10, weight: .black))
                    .tracking(2.0)
                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
            }
        }
    }

    @ViewBuilder
    func miniGridDot(day: Int, color: Color, textColor: Color, isToday: Bool = false) -> some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 32, height: 32)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: isToday ? 2 : 0)
                )

            Text("\(day)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(textColor)
        }
    }

    @ViewBuilder
    func legendPill(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label).font(.caption2).foregroundColor(.gray)
        }
    }

    @ViewBuilder
    func compoundingBar(height: CGFloat, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 4)
                .fill(color)
                .frame(width: 28, height: height)

            Text(label)
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(.gray)
        }
    }

    func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    @ViewBuilder
    var nameInputCardView: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 8)

            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(white: 0.10).opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.15), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color.black.opacity(0.4), radius: 16)

                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(RadialGradient(
                                colors: [Color.orange.opacity(0.35), Color.clear],
                                center: .center, startRadius: 10, endRadius: 70
                            ))
                            .frame(width: 130, height: 130)

                        Image("phoenix_logo")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .yellow], startPoint: .top, endPoint: .bottom)
                            )
                            .shadow(color: .orange.opacity(0.6), radius: 10)
                    }

                    Text("WHO IS RISING?")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .tracking(1.5)
                        .foregroundColor(.orange)
                }
            }
            .frame(height: 180)
            .padding(.horizontal, 4)

            VStack(spacing: 8) {
                Text("YOUR IDENTITY")
                    .font(.caption)
                    .fontWeight(.black)
                    .tracking(2.0)
                    .foregroundColor(.orange)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.orange.opacity(0.12)))

                Text("What is your name?")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Your discipline defines who you become. Enter your name to personalize your profile and journey.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
            }

            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundColor(.orange)
                    .font(.headline)

                TextField("Enter your name", text: $enteredName)
                    .font(.headline)
                    .foregroundColor(.white)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(white: 0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                enteredName.isEmpty ? Color.white.opacity(0.15) : Color.orange.opacity(0.8),
                                lineWidth: 1.5
                            )
                    )
            )
            .padding(.horizontal, 8)
            .padding(.top, 4)

            Spacer(minLength: 12)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Onboarding Card Item Model
struct OnboardingCardItem: Identifiable {
    let id: Int
    let badge: String
    let title: String
    let description: String
    let iconName: String
    let accentColor: Color
}

// swiftlint:enable file_length
