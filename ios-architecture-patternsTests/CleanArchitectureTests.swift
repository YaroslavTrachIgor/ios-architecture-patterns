import Testing
import Foundation
import SwiftData
@testable import ios_architecture_patterns

// MARK: - Mock Repository

final class MockNoteRepository: NoteRepositoryProtocol {
    var notes: [CleanNote] = []

    func fetchAll() -> [CleanNote] {
        notes.sorted { $0.updatedAt > $1.updatedAt }
    }

    func save(_ note: CleanNote) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        }
    }

    func create(title: String, content: String) {
        notes.append(
            CleanNote(id: UUID(), title: title, content: content, createdAt: .now, updatedAt: .now)
        )
    }

    func delete(_ note: CleanNote) {
        notes.removeAll { $0.id == note.id }
    }
}

// MARK: - Use Case Tests

@Suite("Clean Architecture — Use Case Tests")
struct CleanUseCaseTests {

    @Test func fetchNotesReturnsAll() {
        let repo = MockNoteRepository()
        repo.notes = [
            CleanNote(id: UUID(), title: "Note 1", content: "", createdAt: .now, updatedAt: .now),
        ]
        let result = FetchNotesUseCase(repository: repo).execute()
        #expect(result.count == 1)
        #expect(result.first?.title == "Note 1")
    }

    @Test func createNoteAddsToRepository() {
        let repo = MockNoteRepository()
        CreateNoteUseCase(repository: repo).execute(title: "New", content: "Content")
        #expect(repo.notes.count == 1)
        #expect(repo.notes.first?.title == "New")
    }

    @Test func deleteNoteRemovesFromRepository() {
        let repo = MockNoteRepository()
        let note = CleanNote(id: UUID(), title: "Delete Me", content: "", createdAt: .now, updatedAt: .now)
        repo.notes = [note]
        DeleteNoteUseCase(repository: repo).execute(note)
        #expect(repo.notes.isEmpty)
    }

    @Test func saveNoteUpdatesInRepository() {
        let repo = MockNoteRepository()
        let id = UUID()
        repo.notes = [CleanNote(id: id, title: "Old", content: "Old", createdAt: .now, updatedAt: .now)]
        SaveNoteUseCase(repository: repo).execute(
            CleanNote(id: id, title: "New", content: "New", createdAt: .now, updatedAt: .now)
        )
        #expect(repo.notes.first?.title == "New")
    }
}

// MARK: - ViewModel Tests

@Suite("Clean Architecture — ViewModel Tests")
struct CleanViewModelTests {

    private func makeViewModel() -> (CleanNotesViewModel, MockNoteRepository) {
        let repo = MockNoteRepository()
        let vm = CleanNotesViewModel(
            fetchNotesUseCase: FetchNotesUseCase(repository: repo),
            createNoteUseCase: CreateNoteUseCase(repository: repo),
            saveNoteUseCase: SaveNoteUseCase(repository: repo),
            deleteNoteUseCase: DeleteNoteUseCase(repository: repo)
        )
        return (vm, repo)
    }

    @Test func viewModelCreatesAndFetches() {
        let (vm, _) = makeViewModel()
        vm.createNote(title: "Test", content: "Content")
        #expect(vm.notes.count == 1)
    }

    @Test func viewModelDeletesNote() {
        let (vm, _) = makeViewModel()
        vm.createNote(title: "Test", content: "")
        let note = vm.notes[0]
        vm.deleteNote(note)
        #expect(vm.notes.isEmpty)
    }

    @Test func viewModelFiltersNotes() {
        let (vm, _) = makeViewModel()
        vm.createNote(title: "Alpha", content: "Test")
        vm.createNote(title: "Beta", content: "Another")
        vm.searchText = "Alpha"
        #expect(vm.filteredNotes.count == 1)
    }
}

// MARK: - Repository Integration Tests

@Suite("Clean Architecture — Repository Tests")
struct CleanRepositoryTests {

    @Test func swiftDataRepositoryCreateAndFetch() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        let repo = SwiftDataNoteRepository(modelContext: ModelContext(container))

        repo.create(title: "Test Note", content: "Content")
        let notes = repo.fetchAll()
        #expect(notes.count == 1)
        #expect(notes.first?.title == "Test Note")
    }

    @Test func swiftDataRepositoryDelete() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        let repo = SwiftDataNoteRepository(modelContext: ModelContext(container))

        repo.create(title: "To Delete", content: "")
        let note = repo.fetchAll().first!
        repo.delete(note)
        #expect(repo.fetchAll().isEmpty)
    }
}
