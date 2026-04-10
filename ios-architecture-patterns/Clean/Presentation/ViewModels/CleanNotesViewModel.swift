import Foundation
import Observation

@Observable
final class CleanNotesViewModel {
    private(set) var notes: [CleanNote] = []
    var searchText = ""

    private let fetchNotesUseCase: FetchNotesUseCase
    private let createNoteUseCase: CreateNoteUseCase
    private let saveNoteUseCase: SaveNoteUseCase
    private let deleteNoteUseCase: DeleteNoteUseCase

    init(
        fetchNotesUseCase: FetchNotesUseCase,
        createNoteUseCase: CreateNoteUseCase,
        saveNoteUseCase: SaveNoteUseCase,
        deleteNoteUseCase: DeleteNoteUseCase
    ) {
        self.fetchNotesUseCase = fetchNotesUseCase
        self.createNoteUseCase = createNoteUseCase
        self.saveNoteUseCase = saveNoteUseCase
        self.deleteNoteUseCase = deleteNoteUseCase
    }

    var filteredNotes: [CleanNote] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    func fetchNotes() {
        notes = fetchNotesUseCase.execute()
    }

    func createNote(title: String, content: String) {
        createNoteUseCase.execute(title: title, content: content)
        fetchNotes()
    }

    func saveNote(_ note: CleanNote) {
        saveNoteUseCase.execute(note)
        fetchNotes()
    }

    func deleteNote(_ note: CleanNote) {
        deleteNoteUseCase.execute(note)
        fetchNotes()
    }

    func deleteNotes(at offsets: IndexSet) {
        let filtered = filteredNotes
        for index in offsets {
            deleteNoteUseCase.execute(filtered[index])
        }
        fetchNotes()
    }
}
