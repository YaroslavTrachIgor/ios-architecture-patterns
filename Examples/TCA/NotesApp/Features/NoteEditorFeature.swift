import Foundation
import SwiftData

enum NoteEditorFeature {

    // MARK: - State

    struct State: Equatable {
        var note: Note
    }

    // MARK: - Action

    enum Action: Equatable {
        case titleChanged(String)
        case contentChanged(String)
        case save
        case saved(Note)
    }

    // MARK: - Reducer

    static func reducer(context: ModelContext) -> (inout State, Action) -> Effect<Action> {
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
                let snapshot = state.note
                return .run { [context] in
                    let predicate = #Predicate<NoteModel> { $0.id == snapshot.id }
                    var descriptor = FetchDescriptor(predicate: predicate)
                    descriptor.fetchLimit = 1
                    if let model = try? context.fetch(descriptor).first {
                        model.apply(snapshot)
                        try? context.save()
                    }
                    return .saved(snapshot)
                }

            case .saved:
                return .none
            }
        }
    }
}
