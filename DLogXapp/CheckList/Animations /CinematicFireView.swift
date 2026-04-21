import SwiftUI

struct CinematicFireView: View {
    var percentage: Int
    let particleCount = 150
    
    var body: some View {
        GeometryReader { geo in
            let fillWidth = geo.size.width * (CGFloat(percentage) / 100.0)
            
            if percentage > 0 {
                TimelineView(.animation) { timeline in
                    let now = timeline.date.timeIntervalSinceReferenceDate
                    let baseOpacity: Double = 0.85 + 0.15 * sin(now * 10.0)
                    
                    ZStack(alignment: .leading) {
              
                        Rectangle()
                            .fill(LinearGradient(colors: [.red.opacity(0.6), .orange.opacity(0.8), .yellow], startPoint: .leading, endPoint: .trailing))
                            .frame(width: fillWidth + 20)
                            .offset(x: -10)
                            .opacity(baseOpacity)
                            .blur(radius: 4)
                            .mask(
                                HStack(spacing: 0) {
                                    Rectangle().fill(Color.black).frame(width: max(0, fillWidth - 25))
                                    LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 40)
                                    Spacer(minLength: 0)
                                }
                                .padding(.leading, -10)
                            )
                        
                   
                        Canvas { context, size in
                            context.blendMode = .plusLighter
                            
                            for i in 0..<particleCount {
                                let seed = Double(i)
                                
                                let speed = 20.0 + (seed.truncatingRemainder(dividingBy: 30))
                                let lifeSpan = 1.0 + (seed.truncatingRemainder(dividingBy: 1.5))
                                let localTime = (now + seed) * (speed / 15.0)
                                let progress = localTime.truncatingRemainder(dividingBy: lifeSpan) / lifeSpan
                                
                                let startX = -10.0
                                let jaggedReach = (seed * 13.0).truncatingRemainder(dividingBy: 45.0) - 15.0
                                let endX = Double(fillWidth) + jaggedReach
                                
                                let x = startX + (progress * (endX - startX))
                                let baseY = (seed * 87.0).truncatingRemainder(dividingBy: Double(size.height))
                                let y = baseY + sin(now * 4.0 + seed) * (8.0 + seed.truncatingRemainder(dividingBy: 8))
                                let pSize = (3.0 + (seed.truncatingRemainder(dividingBy: 6))) * (1.0 - progress)
                                let opacity = sin(progress * .pi) * 0.9
                                
                                let colorSeed = Int(seed) % 5
                                let color: Color = colorSeed == 0 ? .red : colorSeed == 1 ? .orange : colorSeed == 2 ? .yellow : colorSeed == 3 ? .white.opacity(0.9) : .orange.opacity(0.9)
                                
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
    }
}
