import SwiftUI

struct FullScreenAscensionView: View {
    let particleCount = 200
    
 
    private class TimeTracker {
        var start: TimeInterval? = nil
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
                
                context.blendMode = .plusLighter
                let elapsed = now - startTime
                
                for i in 0..<particleCount {
                    let seed = Double(i)
               
                    _ = 150.0 + (seed.truncatingRemainder(dividingBy: 150.0))
                    let swaySpeed = 1.0 + (seed.truncatingRemainder(dividingBy: 2.0))
                    let swayAmount = 30.0 + (seed.truncatingRemainder(dividingBy: 50.0))
                    
                    let lifeSpan = 6.0 + seed.truncatingRemainder(dividingBy: 4.0)
                    let localTime = elapsed + (seed * 0.5)
                    let lifeProgress = localTime.truncatingRemainder(dividingBy: lifeSpan) / lifeSpan
                    
                    if lifeProgress > 0 {
                        let startY = size.height + 50.0
                        let endY = -50.0
                        let y = startY + (lifeProgress * (endY - startY))
                        let x = (seed * 87.0).truncatingRemainder(dividingBy: size.width) + sin(elapsed * swaySpeed + seed) * swayAmount
                        
                        let scale = max(0, 1.0 - lifeProgress)
                        let pSize = (4.0 + (seed.truncatingRemainder(dividingBy: 8.0))) * scale
                        
                        
                        let opacity = sin(lifeProgress * .pi) * 0.9
                        
                        let colorSeed = Int(seed) % 5
                        let color: Color = colorSeed == 0 ? .red :
                                           colorSeed == 1 ? .orange :
                                           colorSeed == 2 ? .yellow :
                                           colorSeed == 3 ? .white.opacity(0.9) : .orange.opacity(0.9)
                        
                        if opacity > 0 {
                            let rect = CGRect(x: x - pSize/2, y: y - pSize/2, width: pSize, height: pSize)
                            context.opacity = opacity
                            context.fill(Path(ellipseIn: rect), with: .color(color))
                        }
                    }
                }
            }
        }
    }
}
