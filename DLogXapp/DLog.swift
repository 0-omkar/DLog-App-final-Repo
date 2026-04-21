import SwiftUI
import SwiftData

@available(iOS 17.0, *)
@main
struct DLog: App {
   
    @StateObject private var disciplineManager = DisciplineManager()
    
    var body: some Scene {
        WindowGroup {
            if #available(iOS 17.0, *) {
                SplashScreenView()
                    .preferredColorScheme(.dark)
                    .environmentObject(disciplineManager)
            } else {
                Text("Requires iOS 17.0+")
            }
        }
        .modelContainer(for: [DailyLog.self])
    }
}
