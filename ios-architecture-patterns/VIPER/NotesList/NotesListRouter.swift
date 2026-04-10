import Foundation
import Observation

@Observable
final class NotesListRouter: NotesListRouterInput {
    var isEditorPresented = false
    var editingNote: VIPERNote?

    func presentNewNote() {
        editingNote = nil
        isEditorPresented = true
    }

    func presentEditor(for note: VIPERNote) {
        editingNote = note
        isEditorPresented = true
    }

    func dismiss() {
        isEditorPresented = false
        editingNote = nil
    }
}
