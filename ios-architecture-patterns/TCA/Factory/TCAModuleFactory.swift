import SwiftData

typealias TCANotesListStore = TCAStore<NotesListFeature.State, NotesListFeature.Action>
typealias TCANoteEditorStore = TCAStore<NoteEditorFeature.State, NoteEditorFeature.Action>

enum TCAModuleFactory {

    static func makeNotesListStore(context: ModelContext) -> TCANotesListStore {
        TCAStore(
            state: NotesListFeature.State(),
            reduce: NotesListFeature.reducer(context: context)
        )
    }

    static func makeNoteEditorStore(context: ModelContext, note: Note? = nil) -> TCANoteEditorStore {
        TCAStore(
            state: NoteEditorFeature.State(note: note),
            reduce: NoteEditorFeature.reducer(context: context)
        )
    }
}
