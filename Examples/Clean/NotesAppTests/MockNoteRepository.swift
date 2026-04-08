import Foundation
@testable import NotesApp

/// In-memory mock repository for testing use cases without SwiftData.
final class MockNoteRepository: NoteRepositoryProtocol {
    var notes: [NoteEntity] = []
    var shouldThrow = false

    func fetchAll(sortedBy keyPath: KeyPath<NoteEntity, Date>, ascending: Bool) throws -> [NoteEntity] {
        if shouldThrow { throw MockError.forced }
        return notes.sorted {
            ascending
                ? $0[keyPath: keyPath] < $1[keyPath: keyPath]
                : $0[keyPath: keyPath] > $1[keyPath: keyPath]
        }
    }

    func add(_ entity: NoteEntity) throws {
        if shouldThrow { throw MockError.forced }
        notes.append(entity)
    }

    func update(_ entity: NoteEntity) throws {
        if shouldThrow { throw MockError.forced }
        guard let index = notes.firstIndex(where: { $0.id == entity.id }) else {
            throw RepositoryError.notFound(entity.id)
        }
        notes[index] = entity
    }

    func delete(id: UUID) throws {
        if shouldThrow { throw MockError.forced }
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            throw RepositoryError.notFound(id)
        }
        notes.remove(at: index)
    }
}

enum MockError: Error {
    case forced
}
