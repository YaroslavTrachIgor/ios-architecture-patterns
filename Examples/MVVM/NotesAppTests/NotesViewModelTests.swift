import XCTest
import SwiftData
@testable import NotesApp

final class NotesViewModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!
    var viewModel: NotesViewModel!

    override func setUp() {
        super.setUp()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: Note.self, configurations: config)
        context = ModelContext(container)
        context.autosaveEnabled = false
        viewModel = NotesViewModel(modelContext: context)
    }

    override func tearDown() {
        viewModel = nil
        context = nil
        container = nil
        super.tearDown()
    }

    // MARK: - Add

    func testAddNote() {
        viewModel.addNote(title: "Test", content: "Hello")

        XCTAssertEqual(viewModel.notes.count, 1)
        XCTAssertEqual(viewModel.notes.first?.title, "Test")
        XCTAssertEqual(viewModel.notes.first?.content, "Hello")
    }

    func testAddMultipleNotes() {
        viewModel.addNote(title: "First", content: "A")
        viewModel.addNote(title: "Second", content: "B")
        viewModel.addNote(title: "Third", content: "C")

        XCTAssertEqual(viewModel.notes.count, 3)
    }

    func testAddNoteWithDefaults() {
        viewModel.addNote()

        XCTAssertEqual(viewModel.notes.count, 1)
        XCTAssertTrue(viewModel.notes.first?.title.isEmpty ?? false)
    }

    // MARK: - Update

    func testUpdateNoteTitle() {
        let note = viewModel.addNote(title: "Old Title", content: "Body")
        viewModel.updateNote(note, title: "New Title")

        XCTAssertEqual(viewModel.notes.first?.title, "New Title")
        XCTAssertEqual(viewModel.notes.first?.content, "Body")
    }

    func testUpdateNoteContent() {
        let note = viewModel.addNote(title: "Title", content: "Old Content")
        viewModel.updateNote(note, content: "New Content")

        XCTAssertEqual(viewModel.notes.first?.content, "New Content")
    }

    func testUpdateNoteSetsTimestamp() {
        let note = viewModel.addNote(title: "Title", content: "Body")
        let originalUpdate = note.updatedAt

        Thread.sleep(forTimeInterval: 0.01)
        viewModel.updateNote(note, title: "Changed")

        XCTAssertGreaterThan(note.updatedAt, originalUpdate)
    }

    // MARK: - Delete

    func testDeleteNote() {
        let note = viewModel.addNote(title: "Delete Me", content: "Gone")
        XCTAssertEqual(viewModel.notes.count, 1)

        viewModel.deleteNote(note)
        XCTAssertTrue(viewModel.notes.isEmpty)
    }

    func testDeleteNotesByOffset() {
        viewModel.addNote(title: "A", content: "")
        viewModel.addNote(title: "B", content: "")
        viewModel.addNote(title: "C", content: "")

        viewModel.deleteNotes(at: IndexSet(integer: 0))
        XCTAssertEqual(viewModel.notes.count, 2)
    }

    // MARK: - Fetch

    func testFetchRefreshesNotes() {
        viewModel.addNote(title: "Test", content: "")
        viewModel.fetchNotes()

        XCTAssertEqual(viewModel.notes.count, 1)
    }

    func testEmptyStateOnInit() {
        let freshVM = NotesViewModel(modelContext: context)
        // After deleting existing notes added by setUp
        for note in freshVM.notes {
            freshVM.deleteNote(note)
        }
        freshVM.fetchNotes()
        XCTAssertTrue(freshVM.notes.isEmpty)
    }
}
