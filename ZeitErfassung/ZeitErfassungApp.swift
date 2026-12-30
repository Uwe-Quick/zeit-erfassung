import SwiftUI
import SwiftData

@main
struct ZeitErfassungApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Project.self, TimeEntry.self])
    }
}
