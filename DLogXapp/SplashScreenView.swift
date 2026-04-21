//
//  SplashScreenView.swift
//  D-Log.V1.0
//
//  Created by SDC-USER on 26/02/26.
//


import SwiftUI

@available(iOS 17.0, *)
struct SplashScreenView: View {

    @State private var isActive: Bool = false
    
    var body: some View {
        ZStack {
            if isActive {
        
                ContentView()
                 
                    .transition(AnyTransition.opacity)
            } else {
         
                DLogLogoView()
                    .transition(.opacity)
            }
        }
        .onAppear {
           
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    isActive = true
                }
            }
        }
    }
}

@available(iOS 17.0, *)
#Preview {
    SplashScreenView()
        .environmentObject(DisciplineManager())
}
