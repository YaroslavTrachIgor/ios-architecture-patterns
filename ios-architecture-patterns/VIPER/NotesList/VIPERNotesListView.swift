import SwiftUI

struct VIPERNotesListView: View {
    @Bindable var presenter: NotesListPresenter
    @Bindable var router: NotesListRouter
    let editorFactory: (VIPERNote?) -> VIPERNoteEditorView

    var body: some View {
        List {
            ForEach(presenter.filteredNotes) { note in
                Button {
                    presenter.didTapNote(note)
                } label: {
                    NoteRowContent(title: note.title, content: note.content, date: note.updatedAt)
                }
                .tint(.primary)
            }
            .onDelete { offsets in
                presenter.didDeleteNotes(at: offsets)
            }
        }
        .overlay {
            if presenter.filteredNotes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Tap + to create a new note.")
                )
            }
        }
        .navigationTitle("Notes")
        .searchable(text: $presenter.searchText, prompt: "Search notes")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { presenter.didTapAddNote() } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $router.isEditorPresented, onDismiss: {
            presenter.didRefresh()
        }) {
            NavigationStack {
                editorFactory(router.editingNote)
            }
        }
        .refreshable {
            presenter.didRefresh()
        }
        .onAppear {
            presenter.viewDidAppear()
        }
    }
}
