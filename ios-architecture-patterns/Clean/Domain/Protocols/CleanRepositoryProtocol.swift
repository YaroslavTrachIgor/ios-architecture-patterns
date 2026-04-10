import Foundation

protocol NoteRepositoryProtocol {
    func fetchAll() -> [CleanNote]
    func save(_ note: CleanNote)
    func create(title: String, content: String)
    func delete(_ note: CleanNote)
}
