import Foundation

final class FetchNotesUseCase {
    private let repository: NoteRepositoryProtocol
    init(repository: NoteRepositoryProtocol) { self.repository = repository }

    func execute() -> [CleanNote] {
        repository.fetchAll()
    }
}

final class CreateNoteUseCase {
    private let repository: NoteRepositoryProtocol
    init(repository: NoteRepositoryProtocol) { self.repository = repository }

    func execute(title: String, content: String) {
        repository.create(title: title, content: content)
    }
}

final class SaveNoteUseCase {
    private let repository: NoteRepositoryProtocol
    init(repository: NoteRepositoryProtocol) { self.repository = repository }

    func execute(_ note: CleanNote) {
        repository.save(note)
    }
}

final class DeleteNoteUseCase {
    private let repository: NoteRepositoryProtocol
    init(repository: NoteRepositoryProtocol) { self.repository = repository }

    func execute(_ note: CleanNote) {
        repository.delete(note)
    }
}
