import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                TimeTrackingView()
            }
            .tabItem {
                Label("Erfassen", systemImage: "timer")
            }
            NavigationStack {
                ProjectsView()
            }
            .tabItem {
                Label("Projekte", systemImage: "folder")
            }
            NavigationStack {
                ReportsView()
            }
            .tabItem {
                Label("Reports", systemImage: "tablecells")
            }
        }
    }
}
