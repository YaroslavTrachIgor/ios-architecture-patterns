import Foundation
import SwiftData
import Observation

@Observable
final class NotesViewModel {
    private let modelContext: ModelContext

    private(set) var notes: [Note] = []
    var sortOrder: SortOrder = .reverse {
        didSet { fetchNotes() }
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchNotes()
    }

    // MARK: - CRUD

    func fetchNotes() {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.updatedAt, order: sortOrder)]
        )
        do {
            notes = try modelContext.fetch(descriptor)
        } catch {
            notes = []
        }
    }

    @discardableResult
    func addNote(title: String = "", content: String = "") -> Note {
        let note = Note(title: title, content: content)
        modelContext.insert(note)
        save()
        fetchNotes()
        return note
    }

    func updateNote(_ note: Note, title: String? = nil, content: String? = nil) {
        if let title { note.title = title }
        if let content { note.content = content }
        note.updatedAt = .now
        save()
        fetchNotes()
    }

    func deleteNote(_ note: Note) {
        modelContext.delete(note)
        save()
        fetchNotes()
    }

    func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(notes[index])
        }
        save()
        fetchNotes()
    }

    // MARK: - Persistence

    private func save() {
        do {
            try modelContext.save()
        } catch {
            print("Save failed: \(error)")
        }
    }
}
