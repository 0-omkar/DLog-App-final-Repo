import SwiftUI
import SwiftData

@available(iOS 17.0, *)
struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.dayNumber) private var dailyLogs: [DailyLog]
    @State private var showingInfo = false
    @State private var showingSetUp = false
    @Binding var selectedTab: Int
    @EnvironmentObject private var disciplineManager: DisciplineManager

    // Defaults to January 1, 2026, if not explicitly set in the manager
    private var activeStartDate: Date {
        if let start = disciplineManager.goalStartDate { return start }
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = 1
        return Calendar.current.date(from: components) ?? Date()
    }
    
    private var activeEndDate: Date {
        if let end = disciplineManager.goalEndDate { return end }
        return Calendar.current.date(byAdding: .day, value: 119, to: activeStartDate) ?? Date()
    }

    private var goalProgress: (percent: Int, remaining: Int) {
        let calendar = Calendar.current
        let now = Date()
        
        let start = activeStartDate
        let end = activeEndDate
        
        let totalDays = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: end)).day ?? 0
        let adjustedTotal = max(1, totalDays + 1)
        
        if now < start { return (0, adjustedTotal) }
        if now > end { return (100, 0) }
        
        let passedDays = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: now)).day ?? 0
        
        let percent = Int((Double(passedDays) / Double(adjustedTotal)) * 100)
        let remaining = adjustedTotal - passedDays
        return (percent, remaining)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            let title = (disciplineManager.goalTitle?.isEmpty == false) ? disciplineManager.goalTitle! : "120 DAYS CHALLENGE"
                            Text(title.uppercased())
                                .font(.title2)
                                .fontWeight(.black)
                                .foregroundColor(.white)
                                .padding(.top, 10)
                        }
                        
                        Spacer()
                        
                        Button {
                            showingSetUp = true
                        } label: {
                            HStack(spacing: 4) {
                                Text("Set Up")
                                Image(systemName: "chevron.right")
                            }
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                            .padding(.top, 10)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                     
                    VStack(alignment: .leading, spacing: 28) {
                        VStack(spacing: 12) {
                            FitnessLifeGridView(cells: dailyLogs)
                                .frame(height: UIScreen.main.bounds.height * 0.32)
                            
                            HStack {
                                Text("\(goalProgress.percent)% COMPLETED").foregroundColor(.orange)
                                Spacer()
                                Text("\(goalProgress.remaining) DAYS REMAINING").foregroundColor(.gray)
                            }
                            .font(.caption).fontWeight(.bold).padding(.horizontal, 4)
                        }
                        IdentityCardView(selectedDate: Date())
                        TodaysLearningView().padding(.bottom, 20)
                    }
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showingInfo = true } label: { Image(systemName: "info.circle").fontWeight(.bold) }.tint(.orange)
                }
            }
            .onAppear { loadData() }
            .onChange(of: disciplineManager.goalStartDate) { _, _ in loadData() }
            .onChange(of: disciplineManager.goalEndDate) { _, _ in loadData() }
            .sheet(isPresented: $showingSetUp) { SetUpSheet() }
            .alert("Color Psychology", isPresented: $showingInfo) {
                Button("Got it", role: .cancel) { }
            } message: {
                Text("""
            ⚫ Grey (Ash) – Untouched / Incomplete checklist day

            ⚪ White (Spark) – Today (Focus)

            🟠 Orange (Flame) – Checklist burned day

            🟡 Gold (Plasma) – Golden day — Breaking limits
            """)
                .multilineTextAlignment(.leading)
            }
        }
    }
    
    private func loadData() {
        let start = activeStartDate
        let end = activeEndDate
        
        if let firstLog = dailyLogs.first, Calendar.current.isDate(firstLog.date, inSameDayAs: start) {
            return
        }
        
        for log in dailyLogs {
            modelContext.delete(log)
        }
        
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: end)).day ?? 119
        
        for i in 0...days {
            if let date = calendar.date(byAdding: .day, value: i, to: start) {
                let log = DailyLog(date: date, state: .ash, dayNumber: i + 1)
                modelContext.insert(log)
            }
        }
    }
}
