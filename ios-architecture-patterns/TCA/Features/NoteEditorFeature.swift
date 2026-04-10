import Foundation
import SwiftData

enum NoteEditorFeature {

    struct State {
        var title: String
        var content: String
        var note: Note?
        var isSaved = false

        var isNew: Bool { note == nil }
        var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

        init(note: Note? = nil) {
            self.note = note
            self.title = note?.title ?? ""
            self.content = note?.content ?? ""
        }
    }

    enum Action {
        case titleChanged(String)
        case contentChanged(String)
        case save
    }

    static func reducer(context: ModelContext) -> (inout State, Action) -> Void {
        { state, action in
            switch action {
            case .titleChanged(let title):
                state.title = title

            case .contentChanged(let content):
                state.content = content

            case .save:
                let trimmed = state.title.trimmingCharacters(in: .whitespaces)
                if let note = state.note {
                    note.title = trimmed
                    note.content = state.content
                    note.updatedAt = .now
                } else {
                    context.insert(Note(title: trimmed, content: state.content))
                }
                try? context.save()
                state.isSaved = true
            }
        }
    }
}
