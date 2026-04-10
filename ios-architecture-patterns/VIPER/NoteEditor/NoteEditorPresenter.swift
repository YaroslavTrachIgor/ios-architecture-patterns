import Foundation
import Observation

@Observable
final class NoteEditorPresenter: NoteEditorPresenterInput {
    var title: String
    var content: String

    private let note: VIPERNote?
    private let interactor: NoteEditorInteractorInput

    var isNew: Bool { note == nil }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(interactor: NoteEditorInteractorInput, note: VIPERNote?) {
        self.interactor = interactor
        self.note = note
        self.title = note?.title ?? ""
        self.content = note?.content ?? ""
    }

    func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        if var updated = note {
            updated.title = trimmedTitle
            updated.content = content
            interactor.updateNote(updated)
        } else {
            interactor.createNote(title: trimmedTitle, content: content)
        }
    }
}
