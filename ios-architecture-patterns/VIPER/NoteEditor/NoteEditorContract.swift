import Foundation

// MARK: - View → Presenter

protocol NoteEditorPresenterInput: AnyObject {
    var title: String { get set }
    var content: String { get set }
    var isNew: Bool { get }
    var canSave: Bool { get }
    func save()
}

// MARK: - Presenter → Interactor

protocol NoteEditorInteractorInput: AnyObject {
    func createNote(title: String, content: String)
    func updateNote(_ note: VIPERNote)
}
