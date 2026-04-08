import Foundation

/// Encapsulates all business operations on notes.
/// Each method represents a single use case. Complex apps may split these
/// into individual use-case classes; for a notes app, a single aggregate is cleaner.
final class NoteUseCases {
    private let repository: NoteRepositoryProtocol

    init(repository: NoteRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Fetch

    func fetchAllNotes(ascending: Bool = false) throws -> [NoteEntity] {
        try repository.fetchAll(sortedBy: \.updatedAt, ascending: ascending)
    }

    // MARK: - Create

    @discardableResult
    func createNote(title: String = "", content: String = "") throws -> NoteEntity {
        let entity = NoteEntity(title: title, content: content)
        try repository.add(entity)
        return entity
    }

    // MARK: - Update

    func updateNote(_ note: NoteEntity, title: String? = nil, content: String? = nil) throws -> NoteEntity {
        var updated = note
        if let title { updated.title = title }
        if let content { updated.content = content }
        updated.updatedAt = .now
        try repository.update(updated)
        return updated
    }

    // MARK: - Delete

    func deleteNote(id: UUID) throws {
        try repository.delete(id: id)
    }
}
