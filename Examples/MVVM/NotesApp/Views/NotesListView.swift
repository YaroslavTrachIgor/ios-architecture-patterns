import SwiftUI
import SwiftData

struct NotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: NotesViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    notesList(viewModel: viewModel)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { viewModel?.addNote() }) {
                        Label("New Note", systemImage: "plus")
                    }
                }
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = NotesViewModel(modelContext: modelContext)
            }
        }
    }

    @ViewBuilder
    private func notesList(viewModel: NotesViewModel) -> some View {
        if viewModel.notes.isEmpty {
            ContentUnavailableView(
                "No Notes",
                systemImage: "note.text",
                description: Text("Tap + to create your first note.")
            )
        } else {
            List {
                ForEach(viewModel.notes) { note in
                    NavigationLink(destination: NoteEditorView(note: note, viewModel: viewModel)) {
                        NoteRowView(note: note)
                    }
                }
                .onDelete { offsets in
                    viewModel.deleteNotes(at: offsets)
                }
            }
        }
    }
}

// MARK: - Row

private struct NoteRowView: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title.isEmpty ? "Untitled" : note.title)
                .font(.headline)
            Text(note.content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(note.updatedAt, style: .relative)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}
