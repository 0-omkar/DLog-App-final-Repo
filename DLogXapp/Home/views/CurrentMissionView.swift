import SwiftUI

struct CurrentMissionView: View {
    @EnvironmentObject var disciplineManager: DisciplineManager
    
  
    
    var body: some View {
        HStack {
            Image(systemName: "target")
                .foregroundColor(.orange)
            
            Text(disciplineManager.currentMissionText)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.orange.opacity(0.5), lineWidth: 1)
        )
        .onTapGesture {
            handleTap()
        }
    }
    
    private func handleTap() {
        guard let task = disciplineManager.activeTask else { return }
        
        if task.type == .instant {
        
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
          
            disciplineManager.completeTask(task)
            
        } else if task.type == .session {
          
            let generator = UISelectionFeedbackGenerator()
            generator.selectionChanged()
            
        }
    }
}

