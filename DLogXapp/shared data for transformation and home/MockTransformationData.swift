import Foundation

@available(iOS 17.0, *)
struct MockTransformationData {

    static func generate120DayChallenge(startDate: Date? = nil) -> [DailyProgress] {
        let calendar = Calendar.current

        let actualStartDate = startDate ?? calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        
        let today = Date()
        var data: [DailyProgress] = []
        
        for dayOffset in 0..<120 {
            guard let currentDate = calendar.date(byAdding: .day, value: dayOffset, to: actualStartDate) else { continue }
     
            if currentDate > today { break }
            
            let progress = Double(dayOffset) / 120.0
            
            let baseTasks = 5.0 + (9.0 * progress)
            
            let missProbability = max(0, 0.15 - (progress * 0.25))
            let isMiss = Double.random(in: 0...1) < missProbability
            
            let plasmaProbability = 0.05 + (progress * 0.20)
            let isPlasma = Double.random(in: 0...1) < plasmaProbability

            var tasks = 0
            
            if isMiss {
                
                tasks = Int.random(in: 1...3)
            } else if isPlasma {
               
                let peakBonus = Int(progress * 5)
                tasks = Int.random(in: 15...17) + peakBonus
            } else {
              
                let fluctuation = Int.random(in: -1...2)
                tasks = Int(baseTasks) + fluctuation
              
                tasks = max(5, min(tasks, 14))
            }
            
            data.append(DailyProgress(date: currentDate, tasksCompleted: tasks))
        }
        
        return data
    }
    
   
    static func getGridStates(from data: [DailyProgress], startDate: Date) -> (completed: Set<Int>, plasma: Set<Int>) {
        let calendar = Calendar.current
        let startOfStart = calendar.startOfDay(for: startDate)
        
        var completed: Set<Int> = []
        var plasma: Set<Int> = []
        
        for item in data {
            let startOfDay = calendar.startOfDay(for: item.date)
            let components = calendar.dateComponents([.day], from: startOfStart, to: startOfDay)
            let dayNumber = (components.day ?? 0) + 1 
            if item.tasksCompleted >= 15 {
                plasma.insert(dayNumber)
            } else if item.tasksCompleted >= 5 {
                completed.insert(dayNumber)
            }
        }
        
        return (completed, plasma)
    }
}
