import Foundation
import SwiftData
import Observation

@Observable
final class NotesViewModel {
    private(set) var notes: [Note] = []
    var searchText = ""

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    var filteredNotes: [Note] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.content.localizedCaseInsensitiveContains(searchText)
        }
    }

    func fetchNotes() {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        notes = (try? modelContext.fetch(descriptor)) ?? []
    }

    func createNote(title: String, content: String) {
        let note = Note(title: title, content: content)
        modelContext.insert(note)
        try? modelContext.save()
        fetchNotes()
    }

    func updateNote(_ note: Note, title: String, content: String) {
        note.title = title
        note.content = content
        note.updatedAt = .now
        try? modelContext.save()
        fetchNotes()
    }

    func deleteNotes(at offsets: IndexSet) {
        let filtered = filteredNotes
        for index in offsets {
            modelContext.delete(filtered[index])
        }
        try? modelContext.save()
        fetchNotes()
    }

    func deleteNote(_ note: Note) {
        modelContext.delete(note)
        try? modelContext.save()
        fetchNotes()
    }
}
