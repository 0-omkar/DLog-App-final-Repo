import SwiftUI
import SwiftData
import TipKit

@available(iOS 17.0, *)
@main
struct DLog: App {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @StateObject private var disciplineManager = DisciplineManager()

    init() {
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
                .environmentObject(disciplineManager)
                .dismissKeyboardOnTap()
        }
        .modelContainer(for: [Challenge.self, DailyLog.self])
    }
}
