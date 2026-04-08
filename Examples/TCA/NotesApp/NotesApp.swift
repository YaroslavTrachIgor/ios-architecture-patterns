import SwiftUI
import SwiftData

@main
struct NotesApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: NoteModel.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            let store = Store(
                initialState: AppFeature.State(),
                reducer: AppFeature.reducer(context: container.mainContext)
            )
            NotesListView(store: store)
        }
        .modelContainer(container)
    }
}
