import SwiftUI

struct NoteEditorView: View {
    @Bindable var note: Note
    let viewModel: NotesViewModel

    @State private var title: String = ""
    @State private var content: String = ""

    var body: some View {
        Form {
            Section {
                TextField("Title", text: $title)
                    .font(.headline)
            }

            Section("Content") {
                TextEditor(text: $content)
                    .frame(minHeight: 200)
            }

            Section("Info") {
                LabeledContent("Created", value: note.createdAt, format: .dateTime)
                LabeledContent("Updated", value: note.updatedAt, format: .dateTime)
            }
        }
        .navigationTitle(title.isEmpty ? "New Note" : title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            title = note.title
            content = note.content
        }
        .onChange(of: title) { _, newValue in
            viewModel.updateNote(note, title: newValue)
        }
        .onChange(of: content) { _, newValue in
            viewModel.updateNote(note, content: newValue)
        }
    }
}
