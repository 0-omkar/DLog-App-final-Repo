import Foundation
import SwiftData

@available(iOS 17.0, *)
@Model
final class DailyLog: Identifiable {
    var id: UUID = UUID()
    var date: Date
    var state: DayState
    var dayNumber: Int
    var photoFileName: String?
    
    init(id: UUID = UUID(), date: Date, state: DayState, dayNumber: Int, photoFileName: String? = nil) {
        self.id = id
        self.date = date
        self.state = state
        self.dayNumber = dayNumber
        self.photoFileName = photoFileName
    }
}
