import SwiftUI

@MainActor
class EquipmentDetailViewModel: ObservableObject {
    @Published var equipment: Equipment
    @Published var selectedCategory: String = "Spare Parts"
    @Published var documents: [Document] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showDocumentUpload = false
    
    init(equipment: Equipment) {
        self.equipment = equipment
    }
    
    func loadDocuments() {
        guard let equipmentID = equipment.id else { return }
        
        isLoading = true
        Task {
            do {
                documents = try await FirebaseService.shared.fetchDocuments(for: equipmentID, category: selectedCategory)
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func deleteDocument(_ id: String) {
        Task {
            do {
                try await FirebaseService.shared.deleteDocument(id)
                documents.removeAll { $0.id == id }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

struct EquipmentDetailView: View {
    @StateObject private var viewModel: EquipmentDetailViewModel
    @State private var showDeleteAlert = false
    @Environment(\.dismiss) var dismiss
    
    init(equipment: Equipment) {
        _viewModel = StateObject(wrappedValue: EquipmentDetailViewModel(equipment: equipment))
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Equipment Photo
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.2))
                    
                    if let photoURL = viewModel.equipment.photoURL, let url = URL(string: photoURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                        }
                        .clipped()
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "cube.box")
                                .font(.system(size: 40))
                            Text("No Photo")
                                .font(.caption)
                        }
                        .foregroundColor(.gray)
                    }
                }
                .frame(height: 200)
                .padding()
                
                // Equipment Name
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.equipment.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Added: \(viewModel.equipment.createdDate.formatted(date: .long, time: .omitted))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.bottom)
                
                // Category Picker
                Picker("Category", selection: $viewModel.selectedCategory) {
                    ForEach(Equipment.documentCategories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                .onChange(of: viewModel.selectedCategory) { _ in
                    viewModel.loadDocuments()
                }
                
                // Documents List
                if viewModel.documents.isEmpty && !viewModel.isLoading {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        
                        Text("No Documents")
                            .font(.headline)
                        
                        Text("Add documents to this category")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                    .frame(maxHeight: .infinity)
                    .foregroundColor(.gray)
                } else {
                    List {
                        ForEach(viewModel.documents) { document in
                            DocumentRow(document: document)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                if let id = viewModel.documents[index].id {
                                    viewModel.deleteDocument(id)
                                }
                            }
                        }
                    }
                }
            }
            
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .navigationTitle("Equipment Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.showDocumentUpload = true }) {
                    Image(systemName: "doc.badge.plus")
                }
            }
        }
        .sheet(isPresented: $viewModel.showDocumentUpload) {
            DocumentUploadView(
                equipment: viewModel.equipment,
                category: viewModel.selectedCategory,
                isPresented: $viewModel.showDocumentUpload,
                onSave: { viewModel.loadDocuments() }
            )
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "An error occurred")
        }
        .onAppear {
            viewModel.loadDocuments()
        }
    }
}

struct DocumentRow: View {
    let document: Document
    
    var body: some View {
        HStack(spacing: 12) {
            Text(document.categoryEmoji)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(document.name)
                    .font(.headline)
                
                HStack(spacing: 8) {
                    Text(document.fileType.uppercased())
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                    
                    Text(document.uploadDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    NavigationView {
        EquipmentDetailView(equipment: Equipment(name: "Drill #1"))
    }
}