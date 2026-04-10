import SwiftUI

struct CleanNotesListView: View {
    @Bindable var viewModel: CleanNotesViewModel
    @Bindable var router: CleanRouter

    var body: some View {
        List {
            ForEach(viewModel.filteredNotes) { note in
                Button {
                    router.navigateToEditor(note: note)
                } label: {
                    NoteRowContent(title: note.title, content: note.content, date: note.updatedAt)
                }
                .tint(.primary)
            }
            .onDelete { offsets in
                viewModel.deleteNotes(at: offsets)
            }
        }
        .overlay {
            if viewModel.filteredNotes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Tap + to create a new note.")
                )
            }
        }
        .navigationTitle("Notes")
        .searchable(text: $viewModel.searchText, prompt: "Search notes")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { router.presentNewNote() } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $router.isEditorPresented, onDismiss: {
            viewModel.fetchNotes()
        }) {
            NavigationStack {
                CleanNoteEditorView(viewModel: viewModel, note: router.editingNote)
            }
        }
        .refreshable {
            viewModel.fetchNotes()
        }
        .onAppear {
            viewModel.fetchNotes()
        }
    }
}
