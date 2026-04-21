import SwiftUI

@available(iOS 17.0, *)
struct TimeLapsePlayerView: View {
    let imageNames: [String]
    @Environment(\.dismiss) var dismiss
    
    @State private var currentIndex = 0
    @State private var isPlaying = true
   
    @State private var lastUpdate = Date.now
    let frameDuration: TimeInterval = 0.15 // Adjust speed here
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    if !imageNames.isEmpty {
                        TimelineView(.animation) { timeline in
                            let currentPath = imageNames[currentIndex]
                            if let loadedImage = PhotoManager.shared.loadImage(named: currentPath) {
                                Image(uiImage: loadedImage)
                                    .resizable()
                                    .scaledToFit()
                                    .id(currentPath)
                                    .onChange(of: timeline.date) { _, newDate in
                                    // Only advance if playing and the duration has passed
                                    if isPlaying && newDate.timeIntervalSince(lastUpdate) >= frameDuration {
                                        advanceFrame()
                                        lastUpdate = newDate
                                    }
                                }
                            }
                        }
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    isPlaying = false
                                   
                                    let scrubSensitivity: CGFloat = 10.0
                                    let offset = value.translation.width
                                    let framesToMove = Int(offset / scrubSensitivity)
                                    
                                    let newIndex = max(0, min(imageNames.count - 1, currentIndex + framesToMove))
                                    if newIndex != currentIndex {
                                        currentIndex = newIndex
                                    }
                                }
                        )
                    }
                    
                    if !isPlaying {
                        Image(systemName: "pause.circle.fill")
                            .font(.system(size: 70))
                            .foregroundStyle(.white.opacity(0.8))
                            .transition(.scale(scale: 0.8).combined(with: .opacity))
                    }
                }
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        // Reset to start if finished, otherwise just toggle
                        if currentIndex == imageNames.count - 1 {
                            currentIndex = 0
                            lastUpdate = Date.now
                        }
                        isPlaying.toggle()
                    }
                }
            }
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Day \(currentIndex + 1) / \(imageNames.count)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.snappy, value: currentIndex)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
    
    private func advanceFrame() {
        if currentIndex < imageNames.count - 1 {
            currentIndex += 1
        } else {
            // Stop at the last frame
            isPlaying = false
        }
    }
}
