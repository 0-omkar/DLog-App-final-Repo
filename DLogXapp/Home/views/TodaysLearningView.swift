import SwiftUI

struct TodaysLearningView: View {
    @AppStorage("todays_learning_note") private var noteText: String = ""
    
    private let cornerRadius: CGFloat = 20

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
          
            Text("TODAY'S LEARNING")
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .padding(.top, 10)
            
        
            ZStack(alignment: .topLeading) {
                if noteText.isEmpty {
                    Text("What did you learn today?  ")
                        .font(.body)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 12)
                        .padding(.top, 12)
                }
                
                TextEditor(text: $noteText)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white)
                    .padding(8)
                    .frame(minHeight: 120)
            }
            .background(RoundedRectangle(cornerRadius: cornerRadius).fill(Color(white: 0.15).opacity(0.6)))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Color.orange.opacity(0.5), lineWidth: 1))
        }
    }
}
