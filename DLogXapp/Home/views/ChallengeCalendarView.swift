//
//  ChallengeCalendarView.swift
//  DLogXapp
//
//  Created for D-Log App Store Launch.
//

import SwiftUI
import UIKit
import SwiftData

// MARK: - Crash-Proof Day Dot Custom View
final class CalendarDayDotView: UIView {
    private let label = UILabel()

    init(dayNumber: Int, fillColor: UIColor, textColor: UIColor, isToday: Bool) {
        super.init(frame: CGRect(x: 0, y: 0, width: 16, height: 16))
        layer.cornerRadius = 8
        layer.masksToBounds = true
        backgroundColor = fillColor

        if isToday {
            layer.borderWidth = 1.0
            layer.borderColor = UIColor.white.cgColor
        }

        label.frame = bounds
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        label.text = "\(dayNumber)"
        label.font = .systemFont(ofSize: dayNumber >= 100 ? 6.5 : 8.0, weight: .bold)
        label.textAlignment = .center
        label.textColor = textColor
        addSubview(label)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: 16, height: 16)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: 16, height: 16)
    }
}

@available(iOS 17.0, *)
struct ChallengeCalendarView: UIViewRepresentable {
    let challenge: Challenge?
    let logs: [DailyLog]
    @Binding var selectedDate: Date
    var onDateSelected: ((DailyLog) -> Void)?

    func makeUIView(context: Context) -> UICalendarView {
        let calendarView = UICalendarView()
        calendarView.calendar = Calendar.current
        calendarView.locale = Locale.current
        calendarView.fontDesign = .rounded
        calendarView.delegate = context.coordinator
        calendarView.tintColor = .systemOrange
        calendarView.backgroundColor = .clear

        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        selection.selectedDate = Calendar.current.dateComponents([.year, .month, .day], from: selectedDate)
        calendarView.selectionBehavior = selection

        let cal = Calendar.current
        let start = min(challenge?.startDate ?? selectedDate, selectedDate)
        let end = max(challenge?.endDate ?? selectedDate, selectedDate)
        let startMonth = cal.date(from: cal.dateComponents([.year, .month], from: start)) ?? start
        let endComponents = cal.dateComponents([.year, .month], from: end)
        let endStart = cal.date(from: endComponents) ?? end
        let endMonth = cal.date(byAdding: .month, value: 1, to: endStart) ?? end
        calendarView.availableDateRange = DateInterval(start: startMonth, end: endMonth)

        calendarView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        calendarView.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)

        return calendarView
    }

    func updateUIView(_ uiView: UICalendarView, context: Context) {
        context.coordinator.parent = self
        if let selection = uiView.selectionBehavior as? UICalendarSelectionSingleDate {
            let target = Calendar.current.dateComponents([.year, .month, .day], from: selectedDate)
            if selection.selectedDate?.year != target.year ||
               selection.selectedDate?.month != target.month ||
               selection.selectedDate?.day != target.day {
                selection.selectedDate = target
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {
        var parent: ChallengeCalendarView

        init(_ parent: ChallengeCalendarView) {
            self.parent = parent
        }

        func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
            guard let dateComponents = dateComponents, let date = dateComponents.date else { return }
            parent.selectedDate = date

            if let matched = parent.logs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                parent.onDateSelected?(matched)
            }
        }

        func calendarView(
            _ calendarView: UICalendarView,
            decorationFor dateComponents: DateComponents
        ) -> UICalendarView.Decoration? {
            guard let date = dateComponents.date else { return nil }
            guard let log = parent.logs.first(where: {
                Calendar.current.isDate($0.date, inSameDayAs: date)
            }) else { return nil }

            let isToday = Calendar.current.isDateInToday(date)
            let colors = decorationColors(for: log, isToday: isToday)

            return .customView {
                CalendarDayDotView(
                    dayNumber: log.dayNumber,
                    fillColor: colors.fill,
                    textColor: colors.text,
                    isToday: isToday
                )
            }
        }

        private func decorationColors(for log: DailyLog, isToday: Bool) -> (fill: UIColor, text: UIColor) {
            if isToday {
                switch log.state {
                case .plasma:
                    return (UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), .black)
                case .flame:
                    return (.systemOrange, .white)
                case .spark, .ash:
                    return (.white, .black)
                }
            } else {
                switch log.state {
                case .plasma:
                    return (UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), .black)
                case .flame:
                    return (.systemOrange, .white)
                case .spark:
                    return (.white, .black)
                case .ash:
                    return (UIColor(white: 0.25, alpha: 1.0), UIColor.white.withAlphaComponent(0.4))
                }
            }
        }
    }
}

// MARK: - Dedicated Challenge Calendar Modal Sheet (Full Modal)
@available(iOS 17.0, *)
struct ChallengeCalendarSheet: View {
    @Environment(\.dismiss) private var dismiss
    let challenge: Challenge?
    let logs: [DailyLog]
    @Binding var selectedLog: DailyLog

    @State private var tempSelectedDate: Date

    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    init(challenge: Challenge?, logs: [DailyLog], selectedLog: Binding<DailyLog>) {
        self.challenge = challenge
        self.logs = logs
        self._selectedLog = selectedLog
        self._tempSelectedDate = State(initialValue: selectedLog.wrappedValue.date)
    }

    private var selectedDayLog: DailyLog? {
        logs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: tempSelectedDate) })
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Native UICalendarView with month-wise paging and day dots
                ChallengeCalendarView(
                    challenge: challenge,
                    logs: logs,
                    selectedDate: $tempSelectedDate
                ) { matchedLog in
                    let generator = UISelectionFeedbackGenerator()
                    generator.selectionChanged()
                    selectedLog = matchedLog
                    dismiss()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Selected Day Info & Inspect Card
                if let currentLog = selectedDayLog {
                    HStack(spacing: 14) {
                        let circleColor = currentLog.state == .ash && Calendar.current.isDateInToday(currentLog.date)
                            ? (isDarkModeEnabled ? Color.white : Color.black)
                            : currentLog.state.color
                        Circle()
                            .fill(circleColor)
                            .frame(width: 14, height: 14)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("DAY \(currentLog.dayNumber)")
                                .font(.headline)
                                .fontWeight(.black)
                                .foregroundColor(isDarkModeEnabled ? .white : .black)

                            Text(formatFullDate(tempSelectedDate))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Button {
                            selectedLog = currentLog
                            dismiss()
                        } label: {
                            Text("Inspect Day")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.orange.opacity(0.18)))
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(isDarkModeEnabled ? Color(white: 0.12) : Color.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(isDarkModeEnabled ? Color.clear : Color.black.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: isDarkModeEnabled ? Color.clear : Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                    .padding(.horizontal, 20)
                }

                Spacer(minLength: 0)
            }
            .background((isDarkModeEnabled ? Color.black : Color(white: 0.97)).ignoresSafeArea())
            .navigationTitle("Select Day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let current = selectedDayLog {
                            selectedLog = current
                        }
                        dismiss()
                    }
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                }
            }
        }
        .preferredColorScheme(isDarkModeEnabled ? .dark : .light)
    }

    private func formatFullDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: date)
    }
}
