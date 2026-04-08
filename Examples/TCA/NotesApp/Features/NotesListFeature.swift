import Foundation
import SwiftData

enum NotesListFeature {

    // MARK: - State

    struct State: Equatable {
        var notes: [Note] = []
        var selectedNoteID: UUID?
        var isLoading = false
    }

    // MARK: - Action

    enum Action: Equatable {
        case onAppear
        case notesLoaded([Note])
        case addNote
        case noteAdded(Note)
        case deleteNotes(IndexSet)
        case notesDeleted
        case selectNote(UUID?)

        // Editor delegate actions
        case noteUpdated(Note)
    }

    // MARK: - Reducer

    static func reducer(context: ModelContext) -> (inout State, Action) -> Effect<Action> {
        { state, action in
            switch action {
            case .onAppear:
                state.isLoading = true
                return .run { [context] in
                    let notes = NotesListFeature.fetchNotes(context: context)
                    return .notesLoaded(notes)
                }

            case .notesLoaded(let notes):
                state.notes = notes
                state.isLoading = false
                return .none

            case .addNote:
                return .run { [context] in
                    let model = NoteModel()
                    context.insert(model)
                    try? context.save()
                    return .noteAdded(model.toNote())
                }

            case .noteAdded(let note):
                state.notes.insert(note, at: 0)
                state.selectedNoteID = note.id
                return .none

            case .deleteNotes(let offsets):
                let idsToDelete = offsets.map { state.notes[$0].id }
                state.notes.remove(atOffsets: offsets)
                return .fireAndForget { [context] in
                    for id in idsToDelete {
                        let predicate = #Predicate<NoteModel> { $0.id == id }
                        var descriptor = FetchDescriptor(predicate: predicate)
                        descriptor.fetchLimit = 1
                        if let model = try? context.fetch(descriptor).first {
                            context.delete(model)
                        }
                    }
                    try? context.save()
                }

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

    // MARK: - Helpers

    static func fetchNotes(context: ModelContext) -> [Note] {
        let descriptor = FetchDescriptor<NoteModel>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return (try? context.fetch(descriptor).map { $0.toNote() }) ?? []
    }
}
