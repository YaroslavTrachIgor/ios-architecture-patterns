import SwiftUI
import SwiftData

struct VIPERMainTabScene: View {
    @Environment(\.modelContext) private var modelContext
    @State private var presenter: NotesListPresenter?
    @State private var router: NotesListRouter?
    @State private var settingsPresenter: SettingsPresenter?
    @State private var dataService: VIPERNoteDataService?

    var body: some View {
        if let presenter, let router, let settingsPresenter, let dataService {
            VIPERMainTabView(
                presenter: presenter,
                router: router,
                settingsPresenter: settingsPresenter,
                dataService: dataService
            )
        } else {
            ProgressView()
                .onAppear { initialize() }
        }
    }

    private func initialize() {
        guard presenter == nil else { return }
        let service = VIPERNoteDataService(modelContext: modelContext)
        let (p, r) = VIPERModuleFactory.makeNotesListModule(dataService: service)

        dataService = service
        presenter = p
        router = r
        settingsPresenter = VIPERModuleFactory.makeSettingsPresenter()
    }
}

private struct VIPERMainTabView: View {
    @Bindable var presenter: NotesListPresenter
    @Bindable var router: NotesListRouter
    let settingsPresenter: SettingsPresenter
    let dataService: VIPERNoteDataService
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                VIPERNotesListView(
                    presenter: presenter,
                    router: router,
                    editorFactory: { note in
                        VIPERModuleFactory.makeNoteEditorView(
                            dataService: dataService,
                            note: note
                        )
                    }
                )
            }
            .tabItem { Label("Notes", systemImage: "note.text") }
            .tag(0)

            NavigationStack {
                VIPERSettingsView(presenter: settingsPresenter)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(1)
        }
    }
}
