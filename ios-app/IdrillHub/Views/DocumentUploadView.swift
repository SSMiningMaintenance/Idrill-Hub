import SwiftUI
import UniformTypeIdentifiers

struct DocumentUploadView: View {
    let equipment: Equipment
    let category: String
    @Binding var isPresented: Bool
    var onSave: () -> Void
    
    @State private var documentName: String = ""
    @State private var selectedFileURL: URL?
    @State private var selectedFileName: String?
    @State private var isUploading = false
    @State private var errorMessage: String?
    @State private var showFileImporter = false
    @State private var fileData: Data?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Document Name") {
                    TextField("Enter document name", text: $documentName)
                }
                
                Section("Document Type") {
                    Text(category)
                        .foregroundColor(.gray)
                }
                
                Section("File") {
                    if let fileName = selectedFileName {
                        HStack {
                            Image(systemName: "doc.fill")
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(fileName)
                                    .font(.headline)
                                
                                if let fileURL = selectedFileURL {
                                    do {
                                        let resources = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                                        let fileSize = ByteCountFormatter.string(fromByteCount: Int64(resources.fileSize ?? 0), countStyle: .file)
                                        Text(fileSize)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    } catch {
                                        // Ignore error
                                    }
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: { selectedFileName = nil; selectedFileURL = nil; fileData = nil }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    } else {
                        Button(action: { showFileImporter = true }) {
                            HStack {
                                Image(systemName: "doc.badge.plus")
                                Text("Select File")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Upload Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: uploadDocument) {
                        if isUploading {
                            ProgressView()
                        } else {
                            Text("Upload")
                        }
                    }
                    .disabled(documentName.isEmpty || selectedFileURL == nil || isUploading)
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.pdf, .image, .plainText, .spreadsheet],
                onCompletion: { result in
                    switch result {
                    case .success(let url):
                        selectedFileURL = url
                        selectedFileName = url.lastPathComponent
                        
                        // Start accessing the security-scoped resource
                        _ = url.startAccessingSecurityScopedResource()
                        
                        do {
                            fileData = try Data(contentsOf: url)
                        } catch {
                            errorMessage = "Could not read file: \(error.localizedDescription)"
                        }
                        
                        url.stopAccessingSecurityScopedResource()
                        
                    case .failure(let error):
                        errorMessage = error.localizedDescription
                    }
                }
            )
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
        }
    }
    
    private func uploadDocument() {
        guard !documentName.isEmpty,
              let fileURL = selectedFileURL,
              let data = fileData,
              let equipmentID = equipment.id else { return }
        
        isUploading = true
        
        Task {
            do {
                let fileName = selectedFileName ?? fileURL.lastPathComponent
                let fileExtension = fileURL.pathExtension
                
                // Upload file to Storage
                let (url, path) = try await StorageService.shared.uploadDocument(
                    data,
                    equipmentID: equipmentID,
                    category: category,
                    fileName: fileName
                )
                
                // Create document record in Firestore
                let document = Document(
                    equipmentID: equipmentID,
                    name: documentName,
                    category: category,
                    fileURL: url,
                    filePath: path,
                    fileType: fileExtension.isEmpty ? "file" : fileExtension,
                    size: Int64(data.count)
                )
                
                _ = try await FirebaseService.shared.addDocument(document)
                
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
    DocumentUploadView(
        equipment: Equipment(name: "Drill #1"),
        category: "Spare Parts",
        isPresented: .constant(true),
        onSave: {}
    )
}