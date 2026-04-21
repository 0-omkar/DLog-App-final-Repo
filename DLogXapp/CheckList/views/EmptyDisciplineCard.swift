//
//  EmptyDisciplineCard.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//


import SwiftUI

struct EmptyDisciplineCard: View {
    var onAdd: () -> Void
    var body: some View {
        Button(action: onAdd) {
            VStack(spacing: 16) {
                Image(systemName: "checklist")
                    .font(.system(size: 40))
                    .foregroundColor(.orange.opacity(0.8))
                
                VStack(spacing: 6) {
                    Text("No Discipline Scheduled")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Tap to build your daily routine.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 50)
            .background(Color(white: 0.1))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.05), style: StrokeStyle(lineWidth: 2, dash: [6]))
            )
        }
        .buttonStyle(.plain)
    }
}