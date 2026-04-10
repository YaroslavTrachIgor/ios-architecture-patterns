import SwiftUI

struct CleanNoteEditorView: View {
    let viewModel: CleanNotesViewModel
    let note: CleanNote?

    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var content = ""

    private var isNew: Bool { note == nil }

    var body: some View {
        Form {
            Section("Title") {
                TextField("Note title", text: $title)
            }
            Section("Content") {
                TextEditor(text: $content)
                    .frame(minHeight: 200)
            }
        }
        .navigationTitle(isNew ? "New Note" : "Edit Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            if let note {
                title = note.title
                content = note.content
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        if var updated = note {
            updated.title = trimmedTitle
            updated.content = content
            viewModel.saveNote(updated)
        } else {
            viewModel.createNote(title: trimmedTitle, content: content)
        }
        dismiss()
    }
}
