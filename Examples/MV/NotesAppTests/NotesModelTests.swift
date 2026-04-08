import XCTest
import SwiftData
@testable import NotesApp

final class NotesModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!

    override func setUp() {
        super.setUp()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: Note.self, configurations: config)
        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    override func tearDown() {
        context = nil
        container = nil
        super.tearDown()
    }

    // MARK: - Create

    func testCreateNote() throws {
        let note = Note(title: "Shopping List", content: "Eggs, Milk, Bread")
        context.insert(note)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Note>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.title, "Shopping List")
        XCTAssertEqual(fetched.first?.content, "Eggs, Milk, Bread")
    }

    func testCreateNoteWithDefaults() {
        let note = Note()
        XCTAssertTrue(note.title.isEmpty)
        XCTAssertTrue(note.content.isEmpty)
        XCTAssertNotNil(note.id)
    }

    // MARK: - Read

    func testFetchMultipleNotes() throws {
        context.insert(Note(title: "First", content: "A"))
        context.insert(Note(title: "Second", content: "B"))
        context.insert(Note(title: "Third", content: "C"))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Note>())
        XCTAssertEqual(fetched.count, 3)
    }

    func testFetchWithSortDescriptor() throws {
        let older = Note(title: "Old", content: "", createdAt: Date.distantPast)
        let newer = Note(title: "New", content: "", createdAt: Date.now)
        context.insert(older)
        context.insert(newer)
        try context.save()

        var descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1

        let fetched = try context.fetch(descriptor)
        XCTAssertEqual(fetched.first?.title, "New")
    }

    // MARK: - Update

    func testUpdateNote() throws {
        let note = Note(title: "Draft", content: "...")
        context.insert(note)
        try context.save()

        note.title = "Final"
        note.content = "Completed content"
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Note>())
        XCTAssertEqual(fetched.first?.title, "Final")
        XCTAssertEqual(fetched.first?.content, "Completed content")
    }

    // MARK: - Delete

    func testDeleteNote() throws {
        let note = Note(title: "To Delete", content: "Bye")
        context.insert(note)
        try context.save()

        context.delete(note)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Note>())
        XCTAssertTrue(fetched.isEmpty)
    }

    func testDeleteOneOfMany() throws {
        let keep = Note(title: "Keep", content: "Stay")
        let remove = Note(title: "Remove", content: "Go")
        context.insert(keep)
        context.insert(remove)
        try context.save()

        context.delete(remove)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Note>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.title, "Keep")
    }
}
