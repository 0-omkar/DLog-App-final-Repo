import Foundation

struct MockDataService {
    static let completedDays: Set<Int> = [2, 3, 5, 8, 12, 13, 14, 20, 21 , 22, 23 , 24 ,25 , 26 , 27]
    static let plasmaDays: Set<Int> = [10, 15]

    @available(iOS 17.0, *)
    static func generateMonthData(for referenceDate: Date) -> [DailyLog?] {
        let calendar = Calendar.current
        let now = Date()
        
        guard let monthInterval = calendar.dateInterval(of: .month, for: referenceDate),
              let range = calendar.range(of: .day, in: .month, for: referenceDate) else {
            return []
        }
        
        let firstDayOfMonth = monthInterval.start
        let weekday = calendar.component(.weekday, from: firstDayOfMonth)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        
        var cells: [DailyLog?] = []
        for _ in 0..<offset { cells.append(nil) }
        
        for day in range {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) else { continue }
            
            let state: DayState
            if calendar.isDate(date, inSameDayAs: now) { state = .spark }
            else if date > now { state = .ash }
            else if plasmaDays.contains(day) { state = .plasma }
            else if completedDays.contains(day) { state = .flame }
            else { state = .ash }
            
            cells.append(DailyLog(date: date, state: state, dayNumber: day))
        }
        return cells
    }
}
