import SwiftUI
import SwiftData

@main
struct ios_architecture_patternsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Note.self)
    }
}
