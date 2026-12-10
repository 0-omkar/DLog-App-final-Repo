import SwiftUI
import PhotosUI
import SwiftData

@available(iOS 17.0, *)
struct IdentityCardView: View {
    let selectedDate: Date

    @Environment(\.modelContext) private var modelContext
    @Query private var dailyLogs: [DailyLog]
    @AppStorage("isDarkModeEnabled") private var isDarkModeEnabled: Bool = true

    @State private var selectedItem: PhotosPickerItem?
    @State private var uiImage: UIImage?
    @State private var showSourceDialog = false
    @State private var showCamera = false
    @State private var showPhotosPicker = false

    private var dayOfYear: Int {
        Calendar.current.ordinality(of: .day, in: .year, for: selectedDate) ?? 1
    }

    private var todayLog: DailyLog? {
        dailyLogs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) })
    }

    private var displayDayNumber: Int {
        todayLog?.dayNumber ?? dayOfYear
    }

    private var dailyQuote: String {
        DailyResourceModel.DailyQuote(dayIndex: dayOfYear).text
    }

    private var dynamicCardHeight: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return min(260, max(195, screenHeight * 0.28))
    }

    private var dynamicDayFontSize: CGFloat {
        UIScreen.main.bounds.height < 750 ? 34 : 40
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { geo in
                    if let image = uiImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    } else {
                        VStack {
                            Spacer()
                            VStack(spacing: 12) {
                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 44, weight: .light))
                                Text("TAP TO CAPTURE DAY \(displayDayNumber)")
                                    .font(.footnote)
                                    .fontWeight(.semibold)
                                    .tracking(1.0)
                            }
                            .foregroundColor(isDarkModeEnabled ? .white.opacity(0.6) : .black.opacity(0.55))
                            Spacer()
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(isDarkModeEnabled ? Color(white: 0.15) : Color(white: 0.94))
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("DAY \(displayDayNumber)")
                        .font(.system(size: dynamicDayFontSize, weight: .black))
                        .foregroundColor(.white)
                        .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 0)

                    Text("“\(dailyQuote)”")
                        .font(.subheadline).italic().fontWeight(.light).foregroundColor(.orange)
                        .lineLimit(2)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    LinearGradient(
                        colors: [.black.opacity(0.9), .black.opacity(0.4), .clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .allowsHitTesting(false)
            }
            .frame(maxWidth: .infinity)
            .frame(height: dynamicCardHeight)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .contentShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        isDarkModeEnabled ? Color.white.opacity(0.15) : Color.orange.opacity(0.3),
                        lineWidth: 1
                    )
            )
            .shadow(color: isDarkModeEnabled ? .clear : Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
            .onTapGesture {
                showSourceDialog = true
            }
            .confirmationDialog("Update Identity Card", isPresented: $showSourceDialog, titleVisibility: .visible) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Take Photo") { showCamera = true }
                }
                Button("Choose from Library") { showPhotosPicker = true }

                if uiImage != nil {
                    Button("Remove Photo", role: .destructive) {
                        uiImage = nil
                        selectedItem = nil
                        todayLog?.photoFileName = nil
                    }
                }

                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Select a photo for Day \(displayDayNumber)")
            }

            .photosPicker(isPresented: $showPhotosPicker, selection: $selectedItem, matching: .images)

            .sheet(isPresented: $showCamera) {
                CameraPicker(image: $uiImage) { newImg in
                    Task {
                        if let fileName = await PhotoManager.shared.saveImage(newImg, for: displayDayNumber) {
                            await MainActor.run {
                                todayLog?.photoFileName = fileName
                            }
                        }
                    }
                }
            }

            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let newImg = UIImage(data: data) {
                        let optimized = PhotoManager.shared.downsampleIfNeeded(image: newImg)
                        await MainActor.run {
                            self.uiImage = optimized
                        }
                        if let fileName = await PhotoManager.shared.saveImage(optimized, for: displayDayNumber) {
                            await MainActor.run {
                                todayLog?.photoFileName = fileName
                            }
                        }
                    }
                }
            }
            .onAppear {
                if let fileName = todayLog?.photoFileName, let image = PhotoManager.shared.loadImage(named: fileName) {
                    self.uiImage = image
                } else {
                    self.uiImage = nil
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ResetIdentityCardPhoto"))) { _ in
                self.uiImage = nil
                self.selectedItem = nil
            }
        }
    }

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onImagePicked: ((UIImage) -> Void)?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
                parent.onImagePicked?(uiImage)
            }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
