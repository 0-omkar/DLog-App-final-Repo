import SwiftUI

struct FullScreenAscensionView: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    let particleCount = 200

    private class TimeTracker {
        var start: TimeInterval?
    }

    private let tracker = TimeTracker()

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate

                if tracker.start == nil {
                    tracker.start = now
                }

                guard let startTime = tracker.start else { return }

                // Dark mode uses additive glow; Light mode uses normal blending so flame particles pop on white
                context.blendMode = isDarkModeEnabled ? .plusLighter : .normal
                let elapsed = now - startTime

                for index in 0..<particleCount {
                    let seed = Double(index)

                    _ = 150.0 + (seed.truncatingRemainder(dividingBy: 150.0))
                    let swaySpeed = 1.0 + (seed.truncatingRemainder(dividingBy: 2.0))
                    let swayAmount = 30.0 + (seed.truncatingRemainder(dividingBy: 50.0))

                    let lifeSpan = 6.0 + seed.truncatingRemainder(dividingBy: 4.0)
                    let localTime = elapsed + (seed * 0.5)
                    let lifeProgress = localTime.truncatingRemainder(dividingBy: lifeSpan) / lifeSpan

                    if lifeProgress > 0 {
                        let startY = size.height + 50.0
                        let endY = -50.0
                        let posY = startY + (lifeProgress * (endY - startY))
                        let sway = sin(elapsed * swaySpeed + seed) * swayAmount
                        let posX = (seed * 87.0).truncatingRemainder(dividingBy: size.width) + sway

                        let scale = max(0, 1.0 - lifeProgress)
                        let pSize = (4.0 + (seed.truncatingRemainder(dividingBy: 8.0))) * scale

                        let opacity = sin(lifeProgress * .pi) * (isDarkModeEnabled ? 0.9 : 0.95)

                        let colorSeed = Int(seed) % 5
                        let color: Color
                        if isDarkModeEnabled {
                            // Dark mode: keep original colors completely untouched
                            color = colorSeed == 0 ? .red :
                                    colorSeed == 1 ? .orange :
                                    colorSeed == 2 ? .yellow :
                                    colorSeed == 3 ? .white.opacity(0.9) : .orange.opacity(0.9)
                        } else {
                            // Light mode: rich, saturated fiery colors with high contrast on white
                            color = colorSeed == 0 ? Color(red: 0.88, green: 0.16, blue: 0.05) :
                                    colorSeed == 1 ? Color(red: 1.0, green: 0.42, blue: 0.0) :
                                    colorSeed == 2 ? Color(red: 0.92, green: 0.28, blue: 0.02) :
                                    colorSeed == 3 ? Color(red: 0.96, green: 0.58, blue: 0.0) :
                                                     Color(red: 0.78, green: 0.08, blue: 0.02)
                        }

                        if opacity > 0 {
                            let rect = CGRect(x: posX - pSize/2, y: posY - pSize/2, width: pSize, height: pSize)
                            context.opacity = opacity
                            context.fill(Path(ellipseIn: rect), with: .color(color))
                        }
                    }
                }
            }
        }
    }
}
