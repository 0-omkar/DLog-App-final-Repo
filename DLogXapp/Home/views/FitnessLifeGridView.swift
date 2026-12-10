import SwiftUI

@available(iOS 17.0, *)
struct FitnessLifeGridView: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    let cells: [DailyLog]
    var isArchived: Bool = false

    private var screenHeight: CGFloat {
        UIScreen.main.bounds.height
    }

    private var circleSize: CGFloat {
        if screenHeight < 750 {
            return 25
        } else if screenHeight > 880 {
            return 29
        } else {
            return 28
        }
    }

    private var rowSpacing: CGFloat {
        if screenHeight < 750 {
            return 10
        } else if screenHeight > 880 {
            return 13
        } else {
            return 12
        }
    }

    private var verticalPadding: CGFloat {
        screenHeight < 750 ? 12 : 16
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    private let cornerRadius: CGFloat = 24

    @State private var scrollPosition: Int?
    @State private var inspectingLog: DailyLog?

    // Dynamic row calculation based on total days in challenge
    private var rowCount: Int {
        max(1, Int(ceil(Double(cells.count) / 7.0)))
    }

    private var isScrollable: Bool {
        rowCount > 6
    }

    private var visibleRows: Int {
        min(6, rowCount)
    }

    // Card height fits minimum 1 row up to maximum 6 rows dynamically based on screen size
    private var calculatedHeight: CGFloat {
        let totalVerticalPadding = verticalPadding * 2
        let totalCircleHeight = CGFloat(visibleRows) * circleSize
        let totalSpacing = CGFloat(max(0, visibleRows - 1)) * rowSpacing
        return totalVerticalPadding + totalCircleHeight + totalSpacing
    }

    private func isToday(date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }

    private func cellFillColor(for cell: DailyLog) -> Color {
        if isToday(date: cell.date) {
            return cell.state == .ash ? .white : cell.state.color
        }
        return cell.state.color
    }

    private func textColor(for cell: DailyLog) -> Color {
        let fill = cellFillColor(for: cell)
        if fill == .white { return .black }
        switch cell.state {
        case .plasma: return .black
        case .flame: return .white
        case .spark: return .black
        case .ash: return Color.white.opacity(0.3)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: rowSpacing) {
                        ForEach(cells) { cell in
                            cellView(for: cell)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, verticalPadding)
                    .scrollTargetLayout()
                }
                .scrollDisabled(!isScrollable)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrollPosition)
                .sensoryFeedback(.selection, trigger: scrollPosition)
                .onAppear {
                    if isScrollable {
                        scrollToBottom(proxy: proxy)
                    }
                }
                .onChange(of: cells.count) { _, _ in
                    if isScrollable {
                        scrollToBottom(proxy: proxy)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: calculatedHeight)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(isDarkModeEnabled ? Color(white: 0.15).opacity(0.6) : Color.white)
        )
        .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Color.orange, lineWidth: 1))
        .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
        .sheet(item: $inspectingLog) { log in
            DayInspectionSheet(log: log, isArchived: isArchived)
        }
    }

    @ViewBuilder
    private func cellView(for cell: DailyLog) -> some View {
        let currentDay = isToday(date: cell.date)
        let fill = cellFillColor(for: cell)
        let fontSize = max(9.0, circleSize * 0.39)

        Button {
            inspectingLog = cell
        } label: {
            ZStack {
                Circle()
                    .fill(fill)
                    .frame(width: circleSize, height: circleSize)
                    .overlay(
                        Circle()
                            .stroke(
                                isDarkModeEnabled
                                    ? Color.white.opacity(currentDay ? 0.9 : 0.0)
                                    : (currentDay
                                        ? Color.orange
                                        : Color.gray.opacity(cell.state == .spark ? 0.35 : 0.0)),
                                lineWidth: currentDay ? 2 : (cell.state == .spark && !isDarkModeEnabled ? 1 : 0)
                            )
                    )
                    .shadow(color: currentDay ? fill.opacity(0.6) : .clear, radius: 4)

                Text("\(cell.dayNumber)")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(textColor(for: cell))
            }
        }
        .buttonStyle(.plain)
        .id(cell.dayNumber)
        .visualEffect { content, proxy in
            let bounds = proxy.bounds(of: .scrollView(axis: .vertical)) ?? CGRect.zero
            let scrollCenter = Double(bounds.height) / 2.0
            let safeCenter = max(scrollCenter, 1.0)
            let midY = Double(proxy.frame(in: .scrollView(axis: .vertical)).midY)
            let distance = midY - scrollCenter

            let normalized = isScrollable ? min(max(distance / safeCenter, -1.0), 1.0) : 0.0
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
