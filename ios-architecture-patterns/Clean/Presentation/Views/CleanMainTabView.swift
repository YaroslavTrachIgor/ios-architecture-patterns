import SwiftUI
import SwiftData

struct CleanMainTabScene: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CleanNotesViewModel?
    @State private var settingsViewModel: CleanSettingsViewModel?
    @State private var router: CleanRouter?

    var body: some View {
        if let viewModel, let settingsViewModel, let router {
            CleanMainTabView(
                viewModel: viewModel,
                settingsViewModel: settingsViewModel,
                router: router
            )
        } else {
            ProgressView()
                .onAppear { initialize() }
        }
    }

    private func initialize() {
        guard viewModel == nil else { return }
        let (vm, r) = CleanModuleFactory.makeNotesModule(context: modelContext)
        viewModel = vm
        router = r
        settingsViewModel = CleanModuleFactory.makeSettingsViewModel()
    }
}

private struct CleanMainTabView: View {
    @Bindable var viewModel: CleanNotesViewModel
    let settingsViewModel: CleanSettingsViewModel
    @Bindable var router: CleanRouter

    var body: some View {
        TabView(selection: $router.selectedTab) {
            NavigationStack {
                CleanNotesListView(viewModel: viewModel, router: router)
            }
            .tabItem { Label("Notes", systemImage: "note.text") }
            .tag(CleanRouter.TabItem.notes)

            NavigationStack {
                CleanSettingsView(viewModel: settingsViewModel)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(CleanRouter.TabItem.settings)
        }
    }
}
