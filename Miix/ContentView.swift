import SwiftUI

struct ContentView: View {
    @State private var model = BakingModel()

    var body: some View {
        TabView {
            Tab("홈", systemImage: "house") { HomeNavigationView() }
            Tab("내 용기", systemImage: "mug") { VesselLibraryView() }
            Tab("기록", systemImage: "book.closed") { MeasurementHistoryView() }
        }
        .tint(Theme.butter)
        .environment(model)
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}
