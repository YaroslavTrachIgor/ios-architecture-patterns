import SwiftUI
import SwiftData

struct TCANotesScene: View {
    @Environment(\.modelContext) private var modelContext
    @State private var store: TCANotesListStore?
    @State private var router = TCARouter()

    var body: some View {
        Group {
            if let store {
                TCANotesListView(store: store, router: router)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if store == nil {
                let s = TCAModuleFactory.makeNotesListStore(context: modelContext)
                s.send(.fetchNotes)
                store = s
            }
        }
    }
}

private struct TCANotesListView: View {
    let store: TCANotesListStore
    @Bindable var router: TCARouter
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        List {
            ForEach(store.state.filteredNotes) { note in
                Button {
                    router.presentEditor(for: note)
                } label: {
                    NoteRowContent(title: note.title, content: note.content, date: note.updatedAt)
                }
                .tint(.primary)
            }
            .onDelete { offsets in
                store.send(.deleteNotes(offsets))
            }
        }
        .overlay {
            if store.state.filteredNotes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Tap + to create a new note.")
                )
            }
        }
        .navigationTitle("Notes — TCA")
        .searchable(
            text: Binding(
                get: { store.state.searchText },
                set: { store.send(.searchTextChanged($0)) }
            ),
            prompt: "Search notes"
        )
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { router.presentNewNote() } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $router.isEditorPresented, onDismiss: {
            store.send(.fetchNotes)
        }) {
            NavigationStack {
                TCANoteEditorView(
                    store: TCAModuleFactory.makeNoteEditorStore(
                        context: modelContext,
                        note: router.editingNote
                    )
                )
            }
        }
        .refreshable {
            store.send(.fetchNotes)
        }
    }
}
