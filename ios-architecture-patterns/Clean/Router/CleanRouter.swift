import Foundation
import Observation

@Observable
final class CleanRouter {

    enum TabItem: Int, Hashable {
        case notes
        case settings
    }

    var selectedTab: TabItem = .notes
    var isEditorPresented = false
    var editingNote: CleanNote?

    func navigateToEditor(note: CleanNote) {
        editingNote = note
        isEditorPresented = true
    }

    func presentNewNote() {
        editingNote = nil
        isEditorPresented = true
    }

    func dismiss() {
        isEditorPresented = false
        editingNote = nil
    }
}
