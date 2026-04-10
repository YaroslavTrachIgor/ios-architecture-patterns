import SwiftUI

struct TCANoteEditorView: View {
    let store: TCANoteEditorStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Title") {
                TextField("Note title", text: Binding(
                    get: { store.state.title },
                    set: { store.send(.titleChanged($0)) }
                ))
            }
            Section("Content") {
                TextEditor(text: Binding(
                    get: { store.state.content },
                    set: { store.send(.contentChanged($0)) }
                ))
                .frame(minHeight: 200)
            }
        }
        .navigationTitle(store.state.isNew ? "New Note" : "Edit Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    store.send(.save)
                    dismiss()
                }
                .disabled(!store.state.canSave)
            }
        }
    }
}
