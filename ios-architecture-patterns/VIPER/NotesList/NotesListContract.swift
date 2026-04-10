import Foundation

// MARK: - View → Presenter

protocol NotesListPresenterInput: AnyObject {
    var notes: [VIPERNote] { get }
    var searchText: String { get set }
    var filteredNotes: [VIPERNote] { get }

    func viewDidAppear()
    func didTapAddNote()
    func didTapNote(_ note: VIPERNote)
    func didDeleteNotes(at offsets: IndexSet)
    func didRefresh()
}

// MARK: - Presenter → Interactor

protocol NotesListInteractorInput: AnyObject {
    func fetchNotes()
    func deleteNote(_ note: VIPERNote)
}

// MARK: - Interactor → Presenter

protocol NotesListInteractorOutput: AnyObject {
    func didFetchNotes(_ notes: [VIPERNote])
}

// MARK: - Presenter → Router

protocol NotesListRouterInput: AnyObject {
    var isEditorPresented: Bool { get set }
    var editingNote: VIPERNote? { get set }

    func presentNewNote()
    func presentEditor(for note: VIPERNote)
}
