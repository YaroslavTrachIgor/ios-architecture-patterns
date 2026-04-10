import SwiftUI

struct VIPERNoteEditorView: View {
    @Bindable var presenter: NoteEditorPresenter
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Title") {
                TextField("Note title", text: $presenter.title)
            }
            Section("Content") {
                TextEditor(text: $presenter.content)
                    .frame(minHeight: 200)
            }
        }
        .navigationTitle(presenter.isNew ? "New Note" : "Edit Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    presenter.save()
                    dismiss()
                }
                .disabled(!presenter.canSave)
            }
        }
    }
}
