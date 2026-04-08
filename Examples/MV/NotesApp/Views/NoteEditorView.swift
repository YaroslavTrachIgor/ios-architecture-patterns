import SwiftUI

struct NoteEditorView: View {
    @Bindable var note: Note

    var body: some View {
        Form {
            Section {
                TextField("Title", text: $note.title)
                    .font(.headline)
            }

            Section("Content") {
                TextEditor(text: $note.content)
                    .frame(minHeight: 200)
            }

            Section("Info") {
                LabeledContent("Created", value: note.createdAt, format: .dateTime)
                LabeledContent("Updated", value: note.updatedAt, format: .dateTime)
            }
        }
        .navigationTitle(note.title.isEmpty ? "New Note" : note.title)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: note.title) { _, _ in note.updatedAt = .now }
        .onChange(of: note.content) { _, _ in note.updatedAt = .now }
    }
}
