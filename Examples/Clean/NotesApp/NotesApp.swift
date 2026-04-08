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
            let repository = SwiftDataNoteRepository(modelContext: container.mainContext)
            let useCases = NoteUseCases(repository: repository)
            let viewModel = NotesViewModel(useCases: useCases)
            NotesListView(viewModel: viewModel)
        }
        .modelContainer(container)
    }
}
