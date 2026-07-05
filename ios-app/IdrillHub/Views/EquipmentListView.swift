import SwiftUI

@MainActor
class EquipmentListViewModel: ObservableObject {
    @Published var equipment: [Equipment] = []
    @Published var isLoading = false
    @Published var showAddSheet = false
    @Published var errorMessage: String?
    
    func loadEquipment() {
        isLoading = true
        Task {
            do {
                equipment = try await FirebaseService.shared.fetchEquipment()
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func deleteEquipment(_ id: String) {
        Task {
            do {
                try await FirebaseService.shared.deleteEquipment(id)
                equipment.removeAll { $0.id == id }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

struct EquipmentListView: View {
    @StateObject private var viewModel = EquipmentListViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.equipment.isEmpty && !viewModel.isLoading {
                    VStack(spacing: 20) {
                        Image(systemName: "cube.box")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No Equipment")
                            .font(.headline)
                        
                        Text("Add your first piece of equipment to get started")
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { viewModel.showAddSheet = true }) {
                            Label("Add Equipment", systemImage: "plus.circle.fill")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                } else {
                    List {
                        ForEach(viewModel.equipment) { item in
                            NavigationLink(destination: EquipmentDetailView(equipment: item)) {
                                EquipmentRow(equipment: item)
                            }
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                if let id = viewModel.equipment[index].id {
                                    viewModel.deleteEquipment(id)
                                }
                            }
                        }
                    }
                }
                
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            .navigationTitle("Equipment")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.showAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { viewModel.loadEquipment() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddEquipmentView(isPresented: $viewModel.showAddSheet) {
                    viewModel.loadEquipment()
                }
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "An error occurred")
            }
        }
        .onAppear {
            viewModel.loadEquipment()
        }
    }
}

struct EquipmentRow: View {
    let equipment: Equipment
    
    var body: some View {
        HStack(spacing: 12) {
            // Photo
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                if let photoURL = equipment.photoURL, let url = URL(string: photoURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    }
                    .frame(width: 60, height: 60)
                    .clipped()
                    .cornerRadius(8)
                } else {
                    Image(systemName: "cube.box")
                        .foregroundColor(.gray)
                }
            }
            
            // Equipment Info
            VStack(alignment: .leading, spacing: 4) {
                Text(equipment.name)
                    .font(.headline)
                
                Text("Added: \(equipment.createdDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    EquipmentListView()
}