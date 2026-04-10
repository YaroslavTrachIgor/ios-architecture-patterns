import SwiftUI
import SwiftData

struct MVVMNotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: NotesViewModel?

    var body: some View {
        Group {
            if let viewModel {
                MVVMNotesContentView(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                let vm = NotesViewModel(modelContext: modelContext)
                vm.fetchNotes()
                viewModel = vm
            }
        }
    }
}

private struct MVVMNotesContentView: View {
    @Bindable var viewModel: NotesViewModel
    @State private var isShowingNewNote = false

    var body: some View {
        List {
            ForEach(viewModel.filteredNotes) { note in
                NavigationLink {
                    MVVMNoteEditorView(viewModel: viewModel, note: note)
                } label: {
                    NoteRowContent(title: note.title, content: note.content, date: note.updatedAt)
                }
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
        .navigationTitle("Notes — MVVM")
        .searchable(text: $viewModel.searchText, prompt: "Search notes")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { isShowingNewNote = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $isShowingNewNote) {
            NavigationStack {
                MVVMNoteEditorView(viewModel: viewModel, note: nil)
            }
        }
        .refreshable {
            viewModel.fetchNotes()
        }
    }
}
