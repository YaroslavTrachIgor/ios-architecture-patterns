import Foundation

final class NotesListInteractor: NotesListInteractorInput {
    weak var output: NotesListInteractorOutput?
    private let dataService: VIPERNoteDataService

    init(dataService: VIPERNoteDataService) {
        self.dataService = dataService
    }

    func fetchNotes() {
        let notes = dataService.fetchAll()
        output?.didFetchNotes(notes)
    }

    func deleteNote(_ note: VIPERNote) {
        dataService.delete(note)
    }
}
