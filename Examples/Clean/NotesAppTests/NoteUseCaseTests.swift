import XCTest
@testable import NotesApp

final class NoteUseCaseTests: XCTestCase {
    var mockRepo: MockNoteRepository!
    var useCases: NoteUseCases!

    override func setUp() {
        super.setUp()
        mockRepo = MockNoteRepository()
        useCases = NoteUseCases(repository: mockRepo)
    }

    override func tearDown() {
        useCases = nil
        mockRepo = nil
        super.tearDown()
    }

    // MARK: - Create

    func testCreateNoteAddsToRepository() throws {
        let note = try useCases.createNote(title: "Hello", content: "World")

        XCTAssertEqual(mockRepo.notes.count, 1)
        XCTAssertEqual(mockRepo.notes.first?.title, "Hello")
        XCTAssertEqual(note.title, "Hello")
    }

    func testCreateNoteWithDefaults() throws {
        let note = try useCases.createNote()

        XCTAssertTrue(note.title.isEmpty)
        XCTAssertTrue(note.content.isEmpty)
        XCTAssertEqual(mockRepo.notes.count, 1)
    }

    // MARK: - Fetch

    func testFetchAllReturnsNotes() throws {
        try useCases.createNote(title: "A", content: "1")
        try useCases.createNote(title: "B", content: "2")

        let fetched = try useCases.fetchAllNotes()
        XCTAssertEqual(fetched.count, 2)
    }

    func testFetchAllDescendingByDefault() throws {
        let older = NoteEntity(title: "Old", createdAt: .distantPast, updatedAt: .distantPast)
        let newer = NoteEntity(title: "New", createdAt: .now, updatedAt: .now)
        mockRepo.notes = [older, newer]

        let fetched = try useCases.fetchAllNotes()
        XCTAssertEqual(fetched.first?.title, "New")
    }

    func testFetchAllAscending() throws {
        let older = NoteEntity(title: "Old", createdAt: .distantPast, updatedAt: .distantPast)
        let newer = NoteEntity(title: "New", createdAt: .now, updatedAt: .now)
        mockRepo.notes = [older, newer]

        let fetched = try useCases.fetchAllNotes(ascending: true)
        XCTAssertEqual(fetched.first?.title, "Old")
    }

    // MARK: - Update

    func testUpdateNoteTitle() throws {
        let note = try useCases.createNote(title: "Original", content: "Body")
        let updated = try useCases.updateNote(note, title: "Changed")

        XCTAssertEqual(updated.title, "Changed")
        XCTAssertEqual(updated.content, "Body")
        XCTAssertEqual(mockRepo.notes.first?.title, "Changed")
    }

    func testUpdateNoteContent() throws {
        let note = try useCases.createNote(title: "Title", content: "Old")
        let updated = try useCases.updateNote(note, content: "New")

        XCTAssertEqual(updated.content, "New")
    }

    func testUpdateSetsNewTimestamp() throws {
        let note = try useCases.createNote(title: "Title", content: "Body")
        let originalDate = note.updatedAt

        Thread.sleep(forTimeInterval: 0.01)
        let updated = try useCases.updateNote(note, title: "Changed")

        XCTAssertGreaterThan(updated.updatedAt, originalDate)
    }

    // MARK: - Delete

    func testDeleteRemovesNote() throws {
        let note = try useCases.createNote(title: "Delete Me", content: "")

        try useCases.deleteNote(id: note.id)
        XCTAssertTrue(mockRepo.notes.isEmpty)
    }

    func testDeleteNonExistentThrows() {
        XCTAssertThrowsError(try useCases.deleteNote(id: UUID()))
    }

    // MARK: - Error Handling

    func testCreateThrowsWhenRepositoryFails() {
        mockRepo.shouldThrow = true
        XCTAssertThrowsError(try useCases.createNote(title: "Fail", content: ""))
    }

    func testFetchThrowsWhenRepositoryFails() {
        mockRepo.shouldThrow = true
        XCTAssertThrowsError(try useCases.fetchAllNotes())
    }
}
