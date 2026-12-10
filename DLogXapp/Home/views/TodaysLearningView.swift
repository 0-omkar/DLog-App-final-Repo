//
//  TodaysLearningView.swift
//  DLogXapp
//

import SwiftUI

@available(iOS 17.0, *)
struct TodaysLearningView: View {
    var todayLog: DailyLog?

    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var fallbackText: String = ""
    private let cornerRadius: CGFloat = 20

    private var dynamicMinHeight: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return min(120, max(85, screenHeight * 0.12))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            Text("TODAY'S LEARNING")
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .padding(.top, 6)

            ZStack(alignment: .topLeading) {
                let currentText = todayLog?.learningNote ?? fallbackText
                if currentText.isEmpty {
                    Text("What did you learn today?")
                        .font(.body)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 12)
                        .padding(.top, 12)
                }

                TextEditor(text: Binding(
                    get: { todayLog?.learningNote ?? fallbackText },
                    set: {
                        if let log = todayLog {
                            log.learningNote = $0
                        } else {
                            fallbackText = $0
                        }
                    }
                ))
                .font(.body)
                .scrollContentBackground(.hidden)
                .foregroundColor(isDarkModeEnabled ? .white : .black)
                .padding(8)
                .frame(minHeight: dynamicMinHeight)
            }
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(isDarkModeEnabled ? Color(white: 0.15).opacity(0.6) : Color.white)
            )
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Color.orange.opacity(0.5), lineWidth: 1))
            .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
    }
}
