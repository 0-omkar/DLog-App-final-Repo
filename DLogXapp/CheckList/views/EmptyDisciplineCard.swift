//
//  EmptyDisciplineCard.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//

import SwiftUI

struct EmptyDisciplineCard: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    var onAdd: () -> Void
    var body: some View {
        Button(action: onAdd) {
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 80, height: 80)

                    Image(systemName: "checklist")
                        .font(.system(size: 38))
                        .foregroundColor(.orange)
                }

                VStack(spacing: 8) {
                    Text("No Discipline Scheduled")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isDarkModeEnabled ? .white : .black)

                    Text("Build your daily routine to activate your habits and track your progress.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.subheadline)
                    Text("Add Habits & Tasks")
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.orange, Color(red: 1.0, green: 0.75, blue: 0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: Color.orange.opacity(0.4), radius: 8, x: 0, y: 3)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 44)
            .background(isDarkModeEnabled ? Color(white: 0.10) : Color.white)
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        isDarkModeEnabled ? Color.white.opacity(0.08) : Color.orange.opacity(0.2),
                        style: StrokeStyle(lineWidth: 2, dash: [6])
                    )
            )
            .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}
