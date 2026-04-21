//
//  ProgressSummaryCard.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//


import SwiftUI

struct ProgressSummaryCard: View {
    var percentage: Int
    var remaining: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(percentage)% COMPLETED")
                    .font(.caption).fontWeight(.bold).foregroundColor(.white)
                    .shadow(color: .black.opacity(0.8), radius: 5, x: 0, y: 2)
                
                GeometryReader { geo in
                    let fillWidth = geo.size.width * (CGFloat(percentage) / 100.0)
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(white: 0.2)).frame(height: 6)
                        Capsule().fill(Color.orange).frame(width: fillWidth, height: 6)
                            .shadow(color: .orange, radius: 4, x: 0, y: 0)
                    }
                }.frame(height: 6)
            }
            Spacer(minLength: 30)
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(remaining)")
                    .font(.title2).fontWeight(.black).foregroundColor(.white)
                    .shadow(color: .black.opacity(0.8), radius: 5, x: 0, y: 2)
                Text(remaining == 1 ? "TASK LEFT" : "TASKS LEFT")
                    .font(.caption2).fontWeight(.bold).foregroundColor(.white.opacity(0.8))
                    .shadow(color: .black.opacity(0.8), radius: 4, x: 0, y: 2)
            }
        }
        .padding(20)
      
        .background(ZStack(alignment: .leading) { Color(white: 0.1); CinematicFireView(percentage: percentage) })
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.05), lineWidth: 1))
        .shadow(color: percentage > 0 ? Color.orange.opacity(0.2) : .clear, radius: 15, x: 0, y: 5)
    }
}
