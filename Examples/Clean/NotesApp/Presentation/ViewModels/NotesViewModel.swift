import Foundation
import Observation

@Observable
final class NotesViewModel {
    private let useCases: NoteUseCases

    private(set) var notes: [NoteEntity] = []
    var errorMessage: String?

    init(useCases: NoteUseCases) {
        self.useCases = useCases
        refresh()
    }

    // MARK: - Public

    func refresh() {
        do {
            notes = try useCases.fetchAllNotes()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addNote() {
        do {
            try useCases.createNote()
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateNote(_ note: NoteEntity, title: String? = nil, content: String? = nil) {
        do {
            _ = try useCases.updateNote(note, title: title, content: content)
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteNote(_ note: NoteEntity) {
        do {
            try useCases.deleteNote(id: note.id)
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            let note = notes[index]
            do {
                try useCases.deleteNote(id: note.id)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        refresh()
    }
}
