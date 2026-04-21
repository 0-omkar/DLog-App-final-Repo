//
//  ChecklistData.swift
//  phoniexV1.0
//
//  Created by SDC-USER on 20/02/26.
//


import Foundation

struct ChecklistData {
    
    static func todayTasks() -> [ChecklistTask] {
        [
            // Core Tasks
            ChecklistTask(date: Calendar.current.date(bySettingHour: 5, minute: 30, second: 0, of: Date())!, activity: "Morning Hydration", type: .instant, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 6, minute: 0, second: 0, of: Date())!, activity: "Gym Session", type: .session, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!, activity: "High-Protein Breakfast", type: .instant, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 9, minute: 30, second: 0, of: Date())!, activity: "GATE Exam Prep", type: .session, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date())!, activity: "iOS App Development", type: .session, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 18, minute: 30, second: 0, of: Date())!, activity: "Evening Walk (7k Steps)", type: .session, category: .core),
            ChecklistTask(date: Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: Date())!, activity: "Plan Tomorrow", type: .instant, category: .core),

            // Add-on Task
            ChecklistTask(date: Calendar.current.date(bySettingHour: 19, minute: 0, second: 0, of: Date())!, activity: "Extra Stretching", type: .session, category: .addon)
        ]
    }
}