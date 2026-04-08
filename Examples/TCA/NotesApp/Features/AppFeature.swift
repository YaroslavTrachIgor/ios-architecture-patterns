import Foundation
import SwiftData

/// Root-level feature that composes NotesListFeature and NoteEditorFeature.
enum AppFeature {

    struct State: Equatable {
        var notesList = NotesListFeature.State()
        var editor: NoteEditorFeature.State?
    }

    enum Action: Equatable {
        case notesList(NotesListFeature.Action)
        case editor(NoteEditorFeature.Action)
    }

    static func reducer(context: ModelContext) -> (inout State, Action) -> Effect<Action> {
        let listReducer = NotesListFeature.reducer(context: context)
        let editorReducer = NoteEditorFeature.reducer(context: context)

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

// MARK: - Effect Mapping

extension Effect {
    func map<NewAction>(_ transform: @escaping (Action) -> NewAction) -> Effect<NewAction> {
        guard let work else { return .none }
        return Effect<NewAction>.run {
            if let action = await work() {
                return transform(action)
            }
            return nil
        }
    }
}
