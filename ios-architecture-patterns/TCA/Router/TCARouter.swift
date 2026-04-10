import Foundation
import Observation

@Observable
final class TCARouter {
    var isEditorPresented = false
    var editingNote: Note?

    func presentNewNote() {
        editingNote = nil
        isEditorPresented = true
    }

    func presentEditor(for note: Note) {
        editingNote = note
        isEditorPresented = true
    }

    func dismiss() {
        isEditorPresented = false
        editingNote = nil
    }
}
