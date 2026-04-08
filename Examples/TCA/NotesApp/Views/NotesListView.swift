import SwiftUI

struct NotesListView: View {
    let store: Store<AppFeature.State, AppFeature.Action>

    private var listState: NotesListFeature.State { store.state.notesList }

    var body: some View {
        NavigationStack {
            Group {
                if listState.isLoading {
                    ProgressView()
                } else if listState.notes.isEmpty {
                    ContentUnavailableView(
                        "No Notes",
                        systemImage: "note.text",
                        description: Text("Tap + to create your first note.")
                    )
                } else {
                    List {
                        ForEach(listState.notes) { note in
                            NavigationLink(destination: editorView(for: note)) {
                                NoteRowView(note: note)
                            }
                        }
                        .onDelete { offsets in
                            store.send(.notesList(.deleteNotes(offsets)))
                        }
                    }
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { store.send(.notesList(.addNote)) }) {
                        Label("New Note", systemImage: "plus")
                    }
                }
            }
            .onAppear {
                store.send(.notesList(.onAppear))
            }
        }
    }

    private func editorView(for note: Note) -> some View {
        NoteEditorView(note: note, store: store)
            .onAppear { store.send(.notesList(.selectNote(note.id))) }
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
