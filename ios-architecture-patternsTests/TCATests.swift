import Testing
import SwiftData
@testable import ios_architecture_patterns

@Suite("TCA — Feature Tests")
struct TCAFeatureTests {

    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        return ModelContext(container)
    }

    // MARK: - NotesListFeature

    @Test func fetchNotesPopulatesState() throws {
        let context = try makeContext()
        context.insert(Note(title: "Test", content: "Content"))
        try context.save()

        let store = TCAModuleFactory.makeNotesListStore(context: context)
        store.send(.fetchNotes)
        #expect(store.state.notes.count == 1)
        #expect(store.state.notes.first?.title == "Test")
    }

    @Test func searchTextChangedUpdatesState() throws {
        let store = TCAModuleFactory.makeNotesListStore(context: try makeContext())
        store.send(.searchTextChanged("query"))
        #expect(store.state.searchText == "query")
    }

    @Test func deleteNoteRemovesFromState() throws {
        let context = try makeContext()
        context.insert(Note(title: "Delete Me", content: ""))
        try context.save()

        let store = TCAModuleFactory.makeNotesListStore(context: context)
        store.send(.fetchNotes)
        #expect(store.state.notes.count == 1)

        store.send(.deleteNote(store.state.notes[0]))
        #expect(store.state.notes.isEmpty)
    }

    @Test func filteredNotesRespectsSearch() throws {
        let context = try makeContext()
        context.insert(Note(title: "Shopping", content: "Milk"))
        context.insert(Note(title: "Work", content: "Meeting"))
        try context.save()

        let store = TCAModuleFactory.makeNotesListStore(context: context)
        store.send(.fetchNotes)
        store.send(.searchTextChanged("Shop"))
        #expect(store.state.filteredNotes.count == 1)
        #expect(store.state.filteredNotes.first?.title == "Shopping")
    }

    // MARK: - NoteEditorFeature

    @Test func editorSaveCreatesNote() throws {
        let context = try makeContext()
        let store = TCAModuleFactory.makeNoteEditorStore(context: context)

        store.send(.titleChanged("New Note"))
        store.send(.contentChanged("Some content"))
        store.send(.save)
        #expect(store.state.isSaved)

        let notes = try context.fetch(FetchDescriptor<Note>())
        #expect(notes.count == 1)
        #expect(notes.first?.title == "New Note")
    }

    @Test func editorCanSaveValidation() throws {
        let store = TCAModuleFactory.makeNoteEditorStore(context: try makeContext())
        #expect(!store.state.canSave)

        store.send(.titleChanged("Title"))
        #expect(store.state.canSave)

        store.send(.titleChanged("   "))
        #expect(!store.state.canSave)
    }

    @Test func editorSaveUpdatesExistingNote() throws {
        let context = try makeContext()
        let note = Note(title: "Original", content: "Original Content")
        context.insert(note)
        try context.save()

        let store = TCAModuleFactory.makeNoteEditorStore(context: context, note: note)
        store.send(.titleChanged("Updated"))
        store.send(.contentChanged("Updated Content"))
        store.send(.save)

        #expect(note.title == "Updated")
        #expect(note.content == "Updated Content")
    }
}
