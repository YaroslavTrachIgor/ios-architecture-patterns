import Testing
import Foundation
import SwiftData
@testable import ios_architecture_patterns

// MARK: - Mocks

final class MockNotesListInteractor: NotesListInteractorInput {
    var fetchNotesCalled = false
    var deletedNotes: [VIPERNote] = []
    var notesToReturn: [VIPERNote] = []
    weak var output: NotesListInteractorOutput?

    func fetchNotes() {
        fetchNotesCalled = true
        output?.didFetchNotes(notesToReturn)
    }

    func deleteNote(_ note: VIPERNote) {
        deletedNotes.append(note)
    }
}

final class MockNotesListRouter: NotesListRouterInput {
    var isEditorPresented = false
    var editingNote: VIPERNote?
    var presentNewNoteCalled = false
    var presentedNote: VIPERNote?

    func presentNewNote() {
        presentNewNoteCalled = true
        isEditorPresented = true
    }

    func presentEditor(for note: VIPERNote) {
        presentedNote = note
        editingNote = note
        isEditorPresented = true
    }
}

final class MockNoteEditorInteractor: NoteEditorInteractorInput {
    var createdNotes: [(title: String, content: String)] = []
    var updatedNotes: [VIPERNote] = []

    func createNote(title: String, content: String) {
        createdNotes.append((title, content))
    }

    func updateNote(_ note: VIPERNote) {
        updatedNotes.append(note)
    }
}

// MARK: - Presenter Tests

@Suite("VIPER — NotesListPresenter Tests")
struct VIPERNotesListPresenterTests {

    private func makeSUT() -> (NotesListPresenter, MockNotesListInteractor, MockNotesListRouter) {
        let interactor = MockNotesListInteractor()
        let router = MockNotesListRouter()
        let presenter = NotesListPresenter(interactor: interactor, router: router)
        interactor.output = presenter
        return (presenter, interactor, router)
    }

    @Test func fetchesNotesOnAppear() {
        let (presenter, interactor, _) = makeSUT()
        interactor.notesToReturn = [
            VIPERNote(id: UUID(), title: "Test", content: "", createdAt: .now, updatedAt: .now),
        ]
        presenter.viewDidAppear()
        #expect(interactor.fetchNotesCalled)
        #expect(presenter.notes.count == 1)
    }

    @Test func filtersNotesBySearch() {
        let (presenter, interactor, _) = makeSUT()
        interactor.notesToReturn = [
            VIPERNote(id: UUID(), title: "Shopping", content: "", createdAt: .now, updatedAt: .now),
            VIPERNote(id: UUID(), title: "Work", content: "", createdAt: .now, updatedAt: .now),
        ]
        presenter.viewDidAppear()
        presenter.searchText = "Shop"
        #expect(presenter.filteredNotes.count == 1)
    }

    @Test func delegatesToRouterForNewNote() {
        let (presenter, _, router) = makeSUT()
        presenter.didTapAddNote()
        #expect(router.presentNewNoteCalled)
    }

    @Test func delegatesToRouterForEditNote() {
        let (presenter, _, router) = makeSUT()
        let note = VIPERNote(id: UUID(), title: "Edit", content: "", createdAt: .now, updatedAt: .now)
        presenter.didTapNote(note)
        #expect(router.presentedNote?.id == note.id)
    }
}

// MARK: - NoteEditorPresenter Tests

@Suite("VIPER — NoteEditorPresenter Tests")
struct VIPERNoteEditorPresenterTests {

    @Test func savesNewNote() {
        let interactor = MockNoteEditorInteractor()
        let presenter = NoteEditorPresenter(interactor: interactor, note: nil)
        presenter.title = "New Title"
        presenter.content = "New Content"
        presenter.save()
        #expect(interactor.createdNotes.count == 1)
        #expect(interactor.createdNotes.first?.title == "New Title")
    }

    @Test func updatesExistingNote() {
        let interactor = MockNoteEditorInteractor()
        let note = VIPERNote(id: UUID(), title: "Old", content: "Old", createdAt: .now, updatedAt: .now)
        let presenter = NoteEditorPresenter(interactor: interactor, note: note)
        presenter.title = "Updated"
        presenter.save()
        #expect(interactor.updatedNotes.count == 1)
        #expect(interactor.updatedNotes.first?.title == "Updated")
    }

    @Test func canSaveValidation() {
        let interactor = MockNoteEditorInteractor()
        let presenter = NoteEditorPresenter(interactor: interactor, note: nil)
        #expect(!presenter.canSave)

        presenter.title = "Valid"
        #expect(presenter.canSave)

        presenter.title = "   "
        #expect(!presenter.canSave)
    }

    @Test func isNewWhenNoExistingNote() {
        let interactor = MockNoteEditorInteractor()
        let presenter = NoteEditorPresenter(interactor: interactor, note: nil)
        #expect(presenter.isNew)
    }

    @Test func isNotNewWhenEditing() {
        let interactor = MockNoteEditorInteractor()
        let note = VIPERNote(id: UUID(), title: "Test", content: "", createdAt: .now, updatedAt: .now)
        let presenter = NoteEditorPresenter(interactor: interactor, note: note)
        #expect(!presenter.isNew)
    }
}

// MARK: - Interactor Integration Tests

@Suite("VIPER — Interactor Integration Tests")
struct VIPERInteractorTests {

    @Test func interactorFetchesFromDataService() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        let context = ModelContext(container)
        context.insert(Note(title: "Test Note", content: "Content"))
        try context.save()

        let service = VIPERNoteDataService(modelContext: context)
        let interactor = NotesListInteractor(dataService: service)

        final class SpyOutput: NotesListInteractorOutput {
            var receivedNotes: [VIPERNote] = []
            func didFetchNotes(_ notes: [VIPERNote]) { receivedNotes = notes }
        }

        let spy = SpyOutput()
        interactor.output = spy
        interactor.fetchNotes()

        #expect(spy.receivedNotes.count == 1)
        #expect(spy.receivedNotes.first?.title == "Test Note")
    }

    @Test func interactorDeletesNote() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        let context = ModelContext(container)
        context.insert(Note(title: "Delete Me", content: ""))
        try context.save()

        let service = VIPERNoteDataService(modelContext: context)
        let notes = service.fetchAll()
        #expect(notes.count == 1)

        let interactor = NotesListInteractor(dataService: service)
        interactor.deleteNote(notes[0])

        #expect(service.fetchAll().isEmpty)
    }
}
