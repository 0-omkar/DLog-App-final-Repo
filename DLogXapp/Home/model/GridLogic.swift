import Foundation

struct GridLogic {
    @available(iOS 17.0, *)
    static func generateGoalData(startDate: Date, endDate: Date, completedDays: Set<Int>, plasmaDays: Set<Int>) -> [DailyLog] {
        let calendar = Calendar.current
        let now = Date()
        let startOfStart = calendar.startOfDay(for: startDate)
        let startOfEnd = calendar.startOfDay(for: endDate)
        
       
        guard let days = calendar.dateComponents([.day], from: startOfStart, to: startOfEnd).day else { return [] }
        let totalDays = max(1, days + 1)
        
        var cells: [DailyLog] = []
        
        for day in 1...totalDays {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: startOfStart) else { continue }
            
            var state: DayState = .ash
            if calendar.isDate(date, inSameDayAs: now) {
                state = .spark 
            } else if date > now {
                state = .ash
            } else if plasmaDays.contains(day) {
                state = .plasma
            } else if completedDays.contains(day) {
                state = .flame
            }
            
            cells.append(DailyLog(date: date, state: state, dayNumber: day))
        }
        return cells
    }
}
