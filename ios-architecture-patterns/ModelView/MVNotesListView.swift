import SwiftUI
import SwiftData

struct MVNotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]
    @State private var searchText = ""
    @State private var isShowingNewNote = false

    private var filteredNotes: [Note] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            ForEach(filteredNotes) { note in
                NavigationLink {
                    MVNoteEditorView(note: note)
                } label: {
                    NoteRowContent(title: note.title, content: note.content, date: note.updatedAt)
                }
            }
            .onDelete(perform: deleteNotes)
        }
        .overlay {
            if filteredNotes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Tap + to create a new note.")
                )
            }
        }
        .navigationTitle("Notes — Model-View")
        .searchable(text: $searchText, prompt: "Search notes")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { isShowingNewNote = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $isShowingNewNote) {
            NavigationStack {
                MVNoteEditorView(note: nil)
            }
        }
    }

    private func deleteNotes(at offsets: IndexSet) {
        let targets = filteredNotes
        for index in offsets {
            modelContext.delete(targets[index])
        }
        try? modelContext.save()
    }
}
