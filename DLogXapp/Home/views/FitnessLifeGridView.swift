import SwiftUI

@available(iOS 17.0, *)
struct FitnessLifeGridView: View {
    let cells: [DailyLog]
    
    private let circleSize: CGFloat = 28
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    private let cornerRadius: CGFloat = 20
    
    @State private var scrollPosition: Int?
    
    private func isToday(date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
 
    private func textColor(for cell: DailyLog) -> Color {
        if isToday(date: cell.date) { return .black }
        
        switch cell.state {
        case .plasma: return .black
        case .flame: return .white
        case .ash: return Color.white.opacity(0.3)
        default: return .white
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
              
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(cells, id: \.dayNumber) { cell in
                                cellView(for: cell)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition(id: $scrollPosition)
                    .sensoryFeedback(.selection, trigger: scrollPosition)
                    .onAppear {
                        scrollToBottom(proxy: proxy)
                    }
              
                    .onChange(of: cells.count) { _, _ in
                        scrollToBottom(proxy: proxy)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(RoundedRectangle(cornerRadius: cornerRadius).fill(Color(white: 0.15).opacity(0.6)))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Color.orange, lineWidth: 1))
        }
    }
    
    @ViewBuilder
    private func cellView(for cell: DailyLog) -> some View {
        ZStack {
            Circle()
                .fill(isToday(date: cell.date) ? Color.white : cell.state.color)
                .frame(width: circleSize, height: circleSize)
                .shadow(color: .white.opacity(isToday(date: cell.date) ? 0.6 : 0.0), radius: 4)
            
            Text("\(cell.dayNumber)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(textColor(for: cell))
        }
        .id(cell.dayNumber)
        .visualEffect { content, proxy in
            let bounds = proxy.bounds(of: .scrollView(axis: .vertical)) ?? CGRect.zero
            let scrollCenter = Double(bounds.height) / 2.0
            let safeCenter = max(scrollCenter, 1.0)
            let midY = Double(proxy.frame(in: .scrollView(axis: .vertical)).midY)
            let distance = midY - scrollCenter
            
            let normalized = min(max(distance / safeCenter, -1.0), 1.0)
            let rotationDegrees = normalized * -55.0
            let scaleValue = CGFloat(1.0 - min(abs(normalized) * 0.2, 0.2))
            let opacityValue = Double(1.0 - min(abs(normalized) * 0.8, 0.8))
            
            return content
                .rotation3DEffect(
                    .degrees(rotationDegrees),
                    axis: (x: 1.0, y: 0.0, z: 0.0),
                    perspective: 0.3
                )
                .scaleEffect(scaleValue)
                .opacity(opacityValue)
        }
    }
  
    private func scrollToBottom(proxy: ScrollViewProxy) {
     
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeOut(duration: 0.3)) {
                if let todayCell = cells.first(where: { isToday(date: $0.date) }) {
            
                    proxy.scrollTo(todayCell.dayNumber, anchor: .center)
                } else if let lastCell = cells.last {
                   
                    proxy.scrollTo(lastCell.dayNumber, anchor: .center)
                }
            }
        }
    }
}
