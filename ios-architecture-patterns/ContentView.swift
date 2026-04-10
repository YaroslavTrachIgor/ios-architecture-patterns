import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    architectureRow(
                        "MVVM",
                        subtitle: "Model — View — ViewModel",
                        icon: "rectangle.3.group"
                    ) {
                        MVVMNotesListView()
                    }
                    architectureRow(
                        "Model-View",
                        subtitle: "Apple's Recommended Pattern",
                        icon: "macwindow"
                    ) {
                        MVNotesListView()
                    }
                    architectureRow(
                        "TCA",
                        subtitle: "Composable Architecture · Redux",
                        icon: "arrow.2.squarepath"
                    ) {
                        TCANotesScene()
                    }
                    architectureRow(
                        "Clean Architecture",
                        subtitle: "Clean Architecture · Uncle Bob",
                        icon: "wand.and.stars"
                    ) {
                        CleanMainTabScene()
                    }
                    architectureRow(
                        "VIPER",
                        subtitle: "View · Interactor · Presenter · Entity · Router",
                        icon: "building.columns"
                    ) {
                        VIPERMainTabScene()
                    }
                } header: {
                    Text("Patterns")
                } footer: {
                    Text("Each pattern implements the same Notes app using SwiftData for persistence.")
                }
            }
            .navigationTitle("iOS Architectures")
        }
    }

    private func architectureRow<D: View>(
        _ title: String,
        subtitle: String,
        icon: String,
        @ViewBuilder destination: @escaping () -> D
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: icon)
                    .foregroundStyle(.tint)
                    .frame(width: 28)
            }
            .padding(.vertical, 4)
        }
    }
}
