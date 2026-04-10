import Foundation

final class NoteEditorInteractor: NoteEditorInteractorInput {
    private let dataService: VIPERNoteDataService

    init(dataService: VIPERNoteDataService) {
        self.dataService = dataService
    }

    func createNote(title: String, content: String) {
        dataService.create(title: title, content: content)
    }

    func updateNote(_ note: VIPERNote) {
        dataService.update(note)
    }
}
