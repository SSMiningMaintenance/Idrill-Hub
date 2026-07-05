import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            EquipmentListView()
                .tabItem {
                    Label("Equipment", systemImage: "cube.box.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}