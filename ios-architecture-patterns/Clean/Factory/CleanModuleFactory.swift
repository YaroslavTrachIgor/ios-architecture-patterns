import SwiftData

enum CleanModuleFactory {

    static func makeNotesModule(context: ModelContext) -> (CleanNotesViewModel, CleanRouter) {
        let repository = SwiftDataNoteRepository(modelContext: context)

        let viewModel = CleanNotesViewModel(
            fetchNotesUseCase: FetchNotesUseCase(repository: repository),
            createNoteUseCase: CreateNoteUseCase(repository: repository),
            saveNoteUseCase: SaveNoteUseCase(repository: repository),
            deleteNoteUseCase: DeleteNoteUseCase(repository: repository)
        )

        return (viewModel, CleanRouter())
    }

    static func makeSettingsViewModel() -> CleanSettingsViewModel {
        CleanSettingsViewModel()
    }
}
