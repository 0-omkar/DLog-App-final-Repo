import SwiftUI
import Charts

@available(iOS 17.0, *)
// Data Model
struct DailyProgress: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let tasksCompleted: Int
}

@available(iOS 17.0, *)
// Main Transformation Graph View
struct TransformationGraphView: View {
    var data: [DailyProgress]
    var selectedDate: Date
  
    var xAxisValues: [Date] {
        guard !data.isEmpty else { return [] }
        let totalDays = data.count
      
        var targetDays = [1, 30, 60, 90, 120]
      
        if !targetDays.contains(totalDays) {
            targetDays.append(totalDays)
        }
    
        return targetDays.compactMap { dayTarget in
            let index = dayTarget - 1
            if index >= 0 && index < data.count {
                return data[index].date
            }
            return nil
        }
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Chart {
                ForEach(data) { item in
                    LineMark(
                        x: .value("Day", item.date),
                        y: .value("Tasks", item.tasksCompleted)
                    )
                    .foregroundStyle(Color.green.gradient)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Day", item.date),
                        y: .value("Tasks", item.tasksCompleted)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.green.opacity(0.4), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
            }
            .chartXAxis {
                AxisMarks(values: xAxisValues) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4]))
                        .foregroundStyle(Color.white.opacity(0.1))
                    
                    AxisTick(stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Color.gray)
                    
                    if let date = value.as(Date.self) {
                        AxisValueLabel {
                            // Formatted to show Month and Day (e.g., "Jan 1") for clarity over 4 months
                            Text(date, format: .dateTime.month(.abbreviated).day())
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .chartXAxisLabel(position: .bottom, alignment: .trailing) {
                Text("TIMELINE")
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .foregroundColor(.gray)
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4]))
                        .foregroundStyle(Color.white.opacity(0.1))
                    
                    AxisValueLabel() {
                        if let intValue = value.as(Int.self) {
                            Text("\(intValue)")
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .chartYAxisLabel(position: .top, alignment: .leading) {
                Text("TASKS")
                    .font(.system(size: 10, weight: .bold, design: .default))
                    .foregroundColor(.gray)
            }
            .animation(.easeInOut(duration: 0.8), value: data)
            .padding(.top, 15)
        }
    }
}
