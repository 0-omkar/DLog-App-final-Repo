import SwiftUI

struct RepayMenuView: View {
    let task: ChecklistTask
    var onCompleteRepayment: () -> Void
    
    @State private var showAlert = true
    @Environment(\.dismiss) var dismiss

    var body: some View {
      
        Color.clear
            .alert("TASK EXPIRED", isPresented: $showAlert) {
              
                ForEach(task.repaymentOptions, id: \.self) { option in
                    Button(option) {
                       
                        let impactGenerator = UIImpactFeedbackGenerator(style: .heavy)
                        impactGenerator.prepare()
                        impactGenerator.impactOccurred()
                        
                        let notificationGenerator = UINotificationFeedbackGenerator()
                        notificationGenerator.notificationOccurred(.success)
                        
                        onCompleteRepayment()
                        dismiss()
                    }
                }
                
              
                Button("Cancel", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("The flame for '\(task.activity)' has died. To restore your progress, complete one penalty:")
            }
    }
}
