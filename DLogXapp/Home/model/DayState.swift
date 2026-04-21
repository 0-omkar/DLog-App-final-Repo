import SwiftUI

enum DayState: String, Codable {
    case ash, spark, flame, plasma
    
    var color: Color {
        switch self {
        case .ash: return Color.gray.opacity(0.3)
        case .spark: return Color.white
        case .flame: return Color.orange
        case .plasma: return Color(red: 1.0, green: 0.84, blue: 0.0)
        }
    }
    
    var textColor: Color {
        switch self {
        case .ash: return .white.opacity(0.5)
        default: return .black
        }
    }
}
