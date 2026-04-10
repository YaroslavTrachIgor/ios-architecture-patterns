import Foundation
import Observation

@Observable
final class NotesListPresenter: NotesListPresenterInput, NotesListInteractorOutput {
    private(set) var notes: [VIPERNote] = []
    var searchText = ""

    let interactor: NotesListInteractorInput
    let router: NotesListRouterInput

    var filteredNotes: [VIPERNote] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    init(interactor: NotesListInteractorInput, router: NotesListRouterInput) {
        self.interactor = interactor
        self.router = router
    }

    // MARK: - NotesListPresenterInput

    func viewDidAppear() {
        interactor.fetchNotes()
    }

    func didTapAddNote() {
        router.presentNewNote()
    }

    func didTapNote(_ note: VIPERNote) {
        router.presentEditor(for: note)
    }

    func didDeleteNotes(at offsets: IndexSet) {
        let filtered = filteredNotes
        for index in offsets {
            interactor.deleteNote(filtered[index])
        }
        interactor.fetchNotes()
    }

    func didRefresh() {
        interactor.fetchNotes()
    }

    // MARK: - NotesListInteractorOutput

    func didFetchNotes(_ notes: [VIPERNote]) {
        self.notes = notes
    }
}
