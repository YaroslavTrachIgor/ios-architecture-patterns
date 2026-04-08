import Foundation

/// Defines the contract for note persistence.
/// The domain layer depends only on this protocol — never on the concrete implementation.
protocol NoteRepositoryProtocol {
    func fetchAll(sortedBy keyPath: KeyPath<NoteEntity, Date>, ascending: Bool) throws -> [NoteEntity]
    func add(_ entity: NoteEntity) throws
    func update(_ entity: NoteEntity) throws
    func delete(id: UUID) throws
}
