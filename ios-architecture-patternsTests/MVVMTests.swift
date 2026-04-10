import Testing
import SwiftData
@testable import ios_architecture_patterns

@Suite("MVVM — NotesViewModel Tests")
struct MVVMNotesViewModelTests {

    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Note.self, configurations: config)
        return ModelContext(container)
    }

    @Test func fetchNotesReturnsEmptyInitially() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.fetchNotes()
        #expect(vm.notes.isEmpty)
    }

    @Test func createNoteAddsToList() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Test", content: "Content")
        #expect(vm.notes.count == 1)
        #expect(vm.notes.first?.title == "Test")
    }

    @Test func deleteNoteRemovesFromList() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Test", content: "Content")
        #expect(vm.notes.count == 1)
        vm.deleteNote(vm.notes[0])
        #expect(vm.notes.isEmpty)
    }

    @Test func updateNoteChangesContent() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Old", content: "Old Content")
        let note = vm.notes[0]
        vm.updateNote(note, title: "New", content: "New Content")
        #expect(vm.notes.first?.title == "New")
        #expect(vm.notes.first?.content == "New Content")
    }

    @Test func searchFiltersNotes() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Shopping List", content: "Milk, eggs")
        vm.createNote(title: "Meeting Notes", content: "Discuss project")
        vm.searchText = "Shopping"
        #expect(vm.filteredNotes.count == 1)
        #expect(vm.filteredNotes.first?.title == "Shopping List")
    }

    @Test func emptySearchReturnsAllNotes() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Note 1", content: "")
        vm.createNote(title: "Note 2", content: "")
        vm.searchText = ""
        #expect(vm.filteredNotes.count == 2)
    }

    @Test func searchByContentAlsoWorks() throws {
        let vm = NotesViewModel(modelContext: try makeContext())
        vm.createNote(title: "Grocery", content: "Buy apples and bananas")
        vm.createNote(title: "Work", content: "Send report")
        vm.searchText = "apples"
        #expect(vm.filteredNotes.count == 1)
        #expect(vm.filteredNotes.first?.title == "Grocery")
    }
}
