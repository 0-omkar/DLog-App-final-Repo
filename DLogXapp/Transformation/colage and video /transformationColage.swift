//
//  SelectedImage.swift
//  phoniexV1.0
//
//  Created by SDC-USER on 23/02/26.
//

import SwiftUI
@available(iOS 17.0, *)

struct SelectedImage: Identifiable {
    let id = UUID()
    let name: String
}

@available(iOS 17.0, *)
struct TransformationPhotoStripView: View {
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true
    @State private var showingCollage = false

    var imagePaths: [String] = []

    var previewImages: [String] {
        Array(imagePaths.prefix(3))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Visual Proof")
                .font(.headline)
                .foregroundColor(isDarkModeEnabled ? .white : .black)

            Button {
                showingCollage = true
            } label: {
                HStack(spacing: 12) {
                    ForEach(previewImages, id: \.self) { imagePath in
                        if let loaded = PhotoManager.shared.loadImage(named: imagePath) {
                            Image(uiImage: loaded)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 70, height: 70)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            isDarkModeEnabled ? Color.white.opacity(0.15) : Color.black.opacity(0.1),
                                            lineWidth: 1
                                        )
                                )
                                .shadow(
                                    color: isDarkModeEnabled ? .black.opacity(0.4) : .black.opacity(0.08),
                                    radius: 4,
                                    x: 0,
                                    y: 2
                                )
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                        .font(.body.bold())
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(isDarkModeEnabled ? Color(UIColor.darkGray).opacity(0.3) : Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isDarkModeEnabled ? Color.clear : Color.black.opacity(0.06), lineWidth: 1)
                )
                .shadow(color: isDarkModeEnabled ? Color.clear : Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            }
            .buttonStyle(.plain)
        }
        .fullScreenCover(isPresented: $showingCollage) {
            TransformationCollageView(imagePaths: imagePaths)
        }
    }
}

struct FullScreenImageView: View {
    let imageName: String
    @Environment(\.dismiss) var dismiss

    @State private var scale: CGFloat = 1.0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if let loadedImg = PhotoManager.shared.loadImage(named: imageName) {
                    Image(uiImage: loadedImg)
                        .resizable()
                        .scaledToFit()
                        .scaleEffect(scale)
                        .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                scale = value.magnitude
                            }
                            .onEnded { _ in

                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    scale = 1.0
                                }
                            }
                    )
                }
            }
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                ToolbarItem(placement: .principal) {
                    Text(imageName.capitalized)
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
@available(iOS 17.0, *)
#Preview("Photo Strip") {
    ZStack {
        Color.black.ignoresSafeArea()
        TransformationPhotoStripView()
            .padding()
    }
}
