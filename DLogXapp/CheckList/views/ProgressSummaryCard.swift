//
//  ProgressSummaryCard.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//

import SwiftUI

struct ProgressSummaryCard: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    var percentage: Int
    var remaining: Int

    private var shadowColor: Color {
        if isDarkModeEnabled {
            return percentage > 0 ? Color.orange.opacity(0.2) : .clear
        }
        return Color.orange.opacity(0.15)
    }

    private var strokeColor: Color {
        isDarkModeEnabled ? Color.white.opacity(0.05) : Color.orange.opacity(0.25)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(percentage)% COMPLETED")
                    .font(.caption).fontWeight(.bold).foregroundColor(isDarkModeEnabled ? .white : .black)
                    .shadow(color: isDarkModeEnabled ? .black.opacity(0.8) : .clear, radius: 5, x: 0, y: 2)

                GeometryReader { geo in
                    let fillWidth = geo.size.width * (CGFloat(percentage) / 100.0)
                    ZStack(alignment: .leading) {
                        Capsule().fill(isDarkModeEnabled ? Color(white: 0.2) : Color(white: 0.88)).frame(height: 6)
                        Capsule().fill(Color.orange).frame(width: fillWidth, height: 6)
                            .shadow(color: .orange, radius: 4, x: 0, y: 0)
                    }
                }.frame(height: 6)
            }
            Spacer(minLength: 30)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(remaining)")
                    .font(.title2).fontWeight(.black).foregroundColor(isDarkModeEnabled ? .white : .black)
                    .shadow(color: isDarkModeEnabled ? .black.opacity(0.8) : .clear, radius: 5, x: 0, y: 2)
                Text(remaining == 1 ? "TASK LEFT" : "TASKS LEFT")
                    .font(.caption2).fontWeight(.bold)
                    .foregroundColor(isDarkModeEnabled ? .white.opacity(0.8) : .black.opacity(0.7))
                    .shadow(color: isDarkModeEnabled ? .black.opacity(0.8) : .clear, radius: 4, x: 0, y: 2)
            }
        }
        .padding(20)
        .background(
            ZStack(alignment: .leading) {
                isDarkModeEnabled ? Color(white: 0.1) : Color.white
                CinematicFireView(percentage: percentage)
            }
        )
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(strokeColor, lineWidth: 1))
        .shadow(color: shadowColor, radius: 12, x: 0, y: 4)
    }
}
