
//  DLogLogoView.swift
//  D-Log.V1.0


import SwiftUI
import CoreHaptics

@available(iOS 17.0, *)
struct DLogLogoView: View {
    
    //Animation State
    @State private var showBird = false
    @State private var showText = false
    @State private var underlineProgress: CGFloat = 0
    @State private var pulse = false
    
    //Haptics State
    @State private var engine: CHHapticEngine?
    
    //Constants
    private let birdSize = CGSize(width: 160, height: 120)
    
    var body: some View {
        ZStack {
            background
            
            VStack(spacing: 20) {
                ZStack {
                    if showBird {
                        SparkEmitter()
                    }
                    bird
                }
                titleBlock
            }
        }
        .onAppear {
            prepareHaptics()
            startAnimationSequence()
        }
    }
}

//Subviews
@available(iOS 17.0, *)
private extension DLogLogoView {
    
    var background: some View {
        ZStack {
         
            Color.black
                .ignoresSafeArea()
            
            RadialGradient(
                colors: [
                    .orange.opacity(pulse ? 0.25 : 0.15),
                    .clear
                ],
                center: .center,
                startRadius: 40,
                endRadius: 240
            )
            .opacity(showBird ? 1 : 0)
        }
    }
    
    var bird: some View {
        Image("phoenix_logo")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: birdSize.width, height: birdSize.height)
            .foregroundStyle(fireGradient)
            .scaleEffect(showBird ? 1 : 0.6)
            .opacity(showBird ? 1 : 0)
            .offset(y: showBird ? 0 : 30)
            .rotation3DEffect(
                .degrees(showBird ? 0 : 35),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.6
            )
            .shadow(
                color: .orange.opacity(pulse ? 0.8 : 0.4),
                radius: pulse ? 28 : 15,
                x: 0,
                y: 5
            )
    }
    
    var titleBlock: some View {
        VStack(spacing: -5) {
            HStack(spacing: 0) {
                Text("D")
                    .foregroundStyle(fireGradient)
                
                Text("-Log")
                    .foregroundStyle(.white)
            }
            .font(.system(size: 72, weight: .black, design: .rounded))
            
            UnderlineShape()
                .fill(fireGradient)
                .frame(width: 220, height: 12)
                .scaleEffect(x: underlineProgress, y: 1, anchor: .leading)
        }
        .opacity(showText ? 1 : 0)
        .offset(y: showText ? 0 : 40)
    }
    
    var fireGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.3, blue: 0.0),
                Color(red: 1.0, green: 0.8, blue: 0.0)
            ],
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }
}

//Animation & Core Haptics Logic
@available(iOS 17.0, *)
private extension DLogLogoView {
    
    func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            print("There was an error creating the engine: \(error.localizedDescription)")
        }
    }
    
    func playRisingPhoenixHaptic() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
      
        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
        let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [intensity, sharpness], relativeTime: 0, duration: 1.2)
        
     
        let intensityCurve = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
            .init(relativeTime: 0.0, value: 0.2), // Starts light
            .init(relativeTime: 0.6, value: 0.6), // Builds up
            .init(relativeTime: 1.2, value: 1.0)  // Max strength
        ], relativeTime: 0)
        
        let sharpnessCurve = CHHapticParameterCurve(parameterID: .hapticSharpnessControl, controlPoints: [
            .init(relativeTime: 0.0, value: 0.2), // Soft rumble
            .init(relativeTime: 0.8, value: 0.5), // Getting sharper
            .init(relativeTime: 1.2, value: 1.0)  // Very sharp peak
        ], relativeTime: 0)
        
        do {
            let pattern = try CHHapticPattern(events: [event], parameterCurves: [intensityCurve, sharpnessCurve])
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Failed to play pattern: \(error.localizedDescription)")
        }
    }
    
    func triggerBasicHaptic(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
    
    func startAnimationSequence() {
        // 1. Bird appears and rises with the new CoreHaptics ramp up
        playRisingPhoenixHaptic()
        withAnimation(.easeOut(duration: 1.2)) {
            showBird = true
        }
        
        // 2. Text snaps into place
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            triggerBasicHaptic(style: .medium)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                showText = true
            }
        }
        
        // 3. Underline draws itself
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            triggerBasicHaptic(style: .light)
            withAnimation(.easeInOut(duration: 0.8)) {
                underlineProgress = 1
            }
        }
        
        // 4. Continuous gentle pulse
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

// Programmatic Spark Emitter
struct SparkEmitter: View {
    @State private var isEmitting = false
    
    let sparkCount = 25
    
    var body: some View {
        ZStack {
            ForEach(0..<sparkCount, id: \.self) { _ in
                Circle()
                    .fill(Color(
                        red: 1.0,
                        green: Double.random(in: 0.3...0.8),
                        blue: 0.0
                    ))
                    .frame(width: CGFloat.random(in: 2...6))
                    .offset(
                        x: CGFloat.random(in: -60...60),
                        y: isEmitting ? -CGFloat.random(in: 80...200) : 40
                    )
                    .scaleEffect(isEmitting ? 0.2 : 1.0)
                    .opacity(isEmitting ? 0 : 0.8)
                    .animation(
                        .easeOut(duration: Double.random(in: 1.0...2.5))
                        .repeatForever(autoreverses: false)
                        .delay(Double.random(in: 0...1.5)),
                        value: isEmitting
                    )
            }
        }
        .onAppear {
            isEmitting = true
        }
    }
}


struct UnderlineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY - 5)
        )
        
        path.addQuadCurve(
            to: CGPoint(x: 0, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY + 5)
        )
        
        return path
    }
}


@available(iOS 17.0, *)
#Preview {
    DLogLogoView()
}
