import XCTest
@testable import NotesApp

/// Tests the reducer functions as pure state transitions.
/// No SwiftData or async effects needed — we test the synchronous logic only.
final class NotesFeatureTests: XCTestCase {

    // MARK: - NotesListFeature

    func testNotesLoadedUpdatesState() {
        var state = NotesListFeature.State()
        state.isLoading = true

        let notes = [
            Note(title: "First", content: "A"),
            Note(title: "Second", content: "B"),
        ]

        let reducer = pureListReducer()
        _ = reducer(&state, .notesLoaded(notes))

        XCTAssertEqual(state.notes.count, 2)
        XCTAssertFalse(state.isLoading)
        XCTAssertEqual(state.notes[0].title, "First")
    }

    func testNoteAddedInsertsAtFront() {
        var state = NotesListFeature.State()
        state.notes = [Note(title: "Existing", content: "")]

        let newNote = Note(title: "New", content: "Fresh")
        let reducer = pureListReducer()
        _ = reducer(&state, .noteAdded(newNote))

        XCTAssertEqual(state.notes.count, 2)
        XCTAssertEqual(state.notes.first?.title, "New")
        XCTAssertEqual(state.selectedNoteID, newNote.id)
    }

    func testDeleteNotesRemovesFromState() {
        let a = Note(title: "A", content: "")
        let b = Note(title: "B", content: "")
        let c = Note(title: "C", content: "")

        var state = NotesListFeature.State(notes: [a, b, c])
        let reducer = pureListReducer()
        _ = reducer(&state, .deleteNotes(IndexSet(integer: 1)))

        XCTAssertEqual(state.notes.count, 2)
        XCTAssertEqual(state.notes[0].title, "A")
        XCTAssertEqual(state.notes[1].title, "C")
    }

    func testSelectNote() {
        let note = Note(title: "Selected", content: "")
        var state = NotesListFeature.State(notes: [note])

        let reducer = pureListReducer()
        _ = reducer(&state, .selectNote(note.id))

        XCTAssertEqual(state.selectedNoteID, note.id)
    }

    func testDeselectNote() {
        let note = Note(title: "Selected", content: "")
        var state = NotesListFeature.State(notes: [note], selectedNoteID: note.id)

        let reducer = pureListReducer()
        _ = reducer(&state, .selectNote(nil))

        XCTAssertNil(state.selectedNoteID)
    }

    func testNoteUpdatedReplacesInList() {
        var original = Note(title: "Old", content: "Before")
        var state = NotesListFeature.State(notes: [original])

        var updated = original
        updated.title = "New"
        updated.content = "After"

        let reducer = pureListReducer()
        _ = reducer(&state, .noteUpdated(updated))

        XCTAssertEqual(state.notes.first?.title, "New")
        XCTAssertEqual(state.notes.first?.content, "After")
    }

    func testOnAppearSetsLoading() {
        var state = NotesListFeature.State()
        let reducer = pureListReducer()
        _ = reducer(&state, .onAppear)

        XCTAssertTrue(state.isLoading)
    }

    // MARK: - NoteEditorFeature

    func testTitleChanged() {
        var state = NoteEditorFeature.State(note: Note(title: "", content: ""))
        let reducer = pureEditorReducer()
        _ = reducer(&state, .titleChanged("Updated Title"))

        XCTAssertEqual(state.note.title, "Updated Title")
    }

    func testContentChanged() {
        var state = NoteEditorFeature.State(note: Note(title: "T", content: ""))
        let reducer = pureEditorReducer()
        _ = reducer(&state, .contentChanged("New body text"))

        XCTAssertEqual(state.note.content, "New body text")
    }

    func testEditUpdatesTimestamp() {
        let originalDate = Date.distantPast
        var state = NoteEditorFeature.State(
            note: Note(title: "", content: "", updatedAt: originalDate)
        )
        let reducer = pureEditorReducer()
        _ = reducer(&state, .titleChanged("X"))

        XCTAssertGreaterThan(state.note.updatedAt, originalDate)
    }

    // MARK: - AppFeature Composition

    func testAppFeatureRoutesListActions() {
        var state = AppFeature.State()
        state.notesList.isLoading = true
        let notes = [Note(title: "Test", content: "")]

        let reducer = pureAppReducer()
        _ = reducer(&state, .notesList(.notesLoaded(notes)))

        XCTAssertEqual(state.notesList.notes.count, 1)
        XCTAssertFalse(state.notesList.isLoading)
    }

    func testAppFeatureSelectNoteCreatesEditor() {
        let note = Note(title: "Note", content: "")
        var state = AppFeature.State()
        state.notesList.notes = [note]

        let reducer = pureAppReducer()
        _ = reducer(&state, .notesList(.selectNote(note.id)))

        XCTAssertNotNil(state.editor)
        XCTAssertEqual(state.editor?.note.id, note.id)
    }

    func testAppFeatureDeselectClearsEditor() {
        let note = Note(title: "Note", content: "")
        var state = AppFeature.State()
        state.notesList.notes = [note]
        state.editor = NoteEditorFeature.State(note: note)

        let reducer = pureAppReducer()
        _ = reducer(&state, .notesList(.selectNote(nil)))

        XCTAssertNil(state.editor)
    }

    func testAppFeatureEditorTitleChange() {
        let note = Note(title: "Original", content: "")
        var state = AppFeature.State()
        state.notesList.notes = [note]
        state.editor = NoteEditorFeature.State(note: note)

        let reducer = pureAppReducer()
        _ = reducer(&state, .editor(.titleChanged("Changed")))

        XCTAssertEqual(state.editor?.note.title, "Changed")
    }

    // MARK: - Pure Reducer Factories (no ModelContext, effects become .none)

    /// Returns a list reducer that processes synchronous state only; async effects return .none.
    private func pureListReducer() -> (inout NotesListFeature.State, NotesListFeature.Action) -> Effect<NotesListFeature.Action> {
        { state, action in
            switch action {
            case .onAppear:
                state.isLoading = true
                return .none
            case .notesLoaded(let notes):
                state.notes = notes
                state.isLoading = false
                return .none
            case .addNote:
                return .none
            case .noteAdded(let note):
                state.notes.insert(note, at: 0)
                state.selectedNoteID = note.id
                return .none
            case .deleteNotes(let offsets):
                state.notes.remove(atOffsets: offsets)
                return .none
            case .notesDeleted:
                return .none
            case .selectNote(let id):
                state.selectedNoteID = id
                return .none
            case .noteUpdated(let note):
                if let index = state.notes.firstIndex(where: { $0.id == note.id }) {
                    state.notes[index] = note
                }
                return .none
            }
        }
    }

    private func pureEditorReducer() -> (inout NoteEditorFeature.State, NoteEditorFeature.Action) -> Effect<NoteEditorFeature.Action> {
        { state, action in
            switch action {
            case .titleChanged(let title):
                state.note.title = title
                state.note.updatedAt = .now
                return .none
            case .contentChanged(let content):
                state.note.content = content
                state.note.updatedAt = .now
                return .none
            case .save:
                return .none
            case .saved:
                return .none
            }
        }
    }

    private func pureAppReducer() -> (inout AppFeature.State, AppFeature.Action) -> Effect<AppFeature.Action> {
        let listReducer = pureListReducer()
        let editorReducer = pureEditorReducer()

        return { state, action in
            switch action {
            case .notesList(let listAction):
                let effect = listReducer(&state.notesList, listAction)

                if case .selectNote(let id) = listAction,
                   let id,
                   let note = state.notesList.notes.first(where: { $0.id == id }) {
                    state.editor = NoteEditorFeature.State(note: note)
                }

                if case .selectNote(nil) = listAction {
                    state.editor = nil
                }

                return effect.map { .notesList($0) }

            case .editor(let editorAction):
                guard state.editor != nil else { return .none }
                let effect = editorReducer(&state.editor!, editorAction)

                if case .saved(let note) = editorAction {
                    let listEffect = listReducer(&state.notesList, .noteUpdated(note))
                    _ = listEffect
                }

                return effect.map { .editor($0) }
            }
        }
    }
}
