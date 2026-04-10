import SwiftData

enum VIPERModuleFactory {

    static func makeNotesListModule(
        dataService: VIPERNoteDataService
    ) -> (presenter: NotesListPresenter, router: NotesListRouter) {
        let interactor = NotesListInteractor(dataService: dataService)
        let router = NotesListRouter()
        let presenter = NotesListPresenter(interactor: interactor, router: router)
        interactor.output = presenter
        return (presenter, router)
    }

    static func makeNoteEditorView(
        dataService: VIPERNoteDataService,
        note: VIPERNote?
    ) -> VIPERNoteEditorView {
        let interactor = NoteEditorInteractor(dataService: dataService)
        let presenter = NoteEditorPresenter(interactor: interactor, note: note)
        return VIPERNoteEditorView(presenter: presenter)
    }

    static func makeSettingsPresenter() -> SettingsPresenter {
        SettingsPresenter(interactor: SettingsInteractor())
    }
}
