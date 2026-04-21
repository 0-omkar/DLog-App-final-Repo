import SwiftUI
import PhotosUI
import SwiftData

@available(iOS 17.0, *)
struct IdentityCardView: View {
    let selectedDate: Date
    
    @Environment(\.modelContext) private var modelContext
    @Query private var dailyLogs: [DailyLog]
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var uiImage: UIImage? = nil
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

    var body: some View {
        if #available(iOS 17.0, *) {
            ZStack(alignment: .bottomLeading) {
                
             
                GeometryReader { geo in
                    if let image = uiImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                          
                            .onTapGesture { showSourceDialog = true }
                    } else {
                        
                        Button {
                            showSourceDialog = true
                        } label: {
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
                                .foregroundColor(.white.opacity(0.6))
                                Spacer()
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(white: 0.15))
                        }
                    }
                }
                
               
                VStack(alignment: .leading, spacing: 8) {
                    Text("DAY \(displayDayNumber)")
                        .font(.system(size: 42, weight: .black))
                        .foregroundColor(.white)
                        .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 0)
                    
                    Text("“\(dailyQuote)”")
                        .font(.headline).italic().fontWeight(.light).foregroundColor(.orange)
                        .lineLimit(2)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                
                .background(LinearGradient(colors: [.black.opacity(0.9), .black.opacity(0.4), .clear], startPoint: .bottom, endPoint: .top))
                .allowsHitTesting(false)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.15), lineWidth: 1))
            .confirmationDialog("Update Identity Card", isPresented: $showSourceDialog, titleVisibility: .visible) {
                Button("Take Photo") { showCamera = true }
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
                    if let data = try? await newItem?.loadTransferable(type: Data.self), let newImg = UIImage(data: data) {
                        self.uiImage = newImg
                        if let fileName = await PhotoManager.shared.saveImage(newImg, for: displayDayNumber) {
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
                }
            }
        }
    }
}


struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onImagePicked: ((UIImage) -> Void)? = nil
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

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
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
