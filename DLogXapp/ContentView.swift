import SwiftUI

@available(iOS 17.0, *)
struct ContentView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            ChecklistView()
                .tabItem {
                    Label("Checklist", systemImage: "checkmark.circle.fill")
                }
                .tag(1)

            TransformationView()
                .tabItem {
                    Label("Transform", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
        }
        .tint(.orange)
    }
}
