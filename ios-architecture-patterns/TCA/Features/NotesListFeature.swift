import Foundation
import SwiftData

enum NotesListFeature {

    struct State {
        var notes: [Note] = []
        var searchText = ""

        var filteredNotes: [Note] {
            guard !searchText.isEmpty else { return notes }
            return notes.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    enum Action {
        case fetchNotes
        case searchTextChanged(String)
        case deleteNote(Note)
        case deleteNotes(IndexSet)
    }

    static func reducer(context: ModelContext) -> (inout State, Action) -> Void {
        { state, action in
            switch action {
            case .fetchNotes:
                let descriptor = FetchDescriptor<Note>(
                    sortBy: [SortDescriptor(\Note.updatedAt, order: .reverse)]
                )
                state.notes = (try? context.fetch(descriptor)) ?? []

            case .searchTextChanged(let text):
                state.searchText = text

            case .deleteNote(let note):
                context.delete(note)
                try? context.save()
                let descriptor = FetchDescriptor<Note>(
                    sortBy: [SortDescriptor(\Note.updatedAt, order: .reverse)]
                )
                state.notes = (try? context.fetch(descriptor)) ?? []

            case .deleteNotes(let offsets):
                let filtered = state.filteredNotes
                for index in offsets { context.delete(filtered[index]) }
                try? context.save()
                let descriptor = FetchDescriptor<Note>(
                    sortBy: [SortDescriptor(\Note.updatedAt, order: .reverse)]
                )
                state.notes = (try? context.fetch(descriptor)) ?? []
            }
        }
    }
}
