import SwiftUI
import PhotosUI

struct AddEquipmentView: View {
    @Binding var isPresented: Bool
    var onSave: () -> Void
    
    @State private var name: String = ""
    @State private var selectedImage: UIImage?
    @State private var isUploading = false
    @State private var errorMessage: String?
    @State private var showImagePicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Equipment Name") {
                    TextField("Enter equipment name", text: $name)
                }
                
                Section("Photo") {
                    if let image = selectedImage {
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 300)
                            
                            Button(action: { selectedImage = nil }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.red)
                                    .padding(8)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                        }
                    }
                    
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        HStack {
                            Image(systemName: "photo")
                            Text("Select Photo")
                        }
                    }
                }
            }
            .navigationTitle("Add Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveEquipment) {
                        if isUploading {
                            ProgressView()
                        } else {
                            Text("Save")
                        }
                    }
                    .disabled(name.isEmpty || isUploading)
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .onChange(of: selectedPhotoItem) { newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        selectedImage = uiImage
                    }
                }
            }
        }
    }
    
    private func saveEquipment() {
        guard !name.isEmpty else { return }
        
        isUploading = true
        
        Task {
            do {
                var equipment = Equipment(name: name)
                
                // Upload photo if selected
                if let image = selectedImage {
                    let (url, path) = try await StorageService.shared.uploadEquipmentPhoto(image, equipmentID: UUID().uuidString)
                    equipment.photoURL = url
                    equipment.photoPath = path
                }
                
                // Save equipment
                _ = try await FirebaseService.shared.addEquipment(equipment)
                
                isUploading = false
                onSave()
                isPresented = false
            } catch {
                errorMessage = error.localizedDescription
                isUploading = false
            }
        }
    }
}

#Preview {
    AddEquipmentView(isPresented: .constant(true), onSave: {})
}