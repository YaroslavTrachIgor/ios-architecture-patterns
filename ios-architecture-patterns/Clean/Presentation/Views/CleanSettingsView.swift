import SwiftUI

struct CleanSettingsView: View {
    let viewModel: CleanSettingsViewModel
    @State private var showingPrivacyPolicy = false
    @State private var showingAbout = false
    @State private var showingRateAlert = false

    var body: some View {
        List {
            Section("General") {
                Button { showingPrivacyPolicy = true } label: {
                    Label("Privacy Policy", systemImage: "hand.raised")
                        .tint(.primary)
                }
                Button { showingRateAlert = true } label: {
                    Label("Rate App", systemImage: "star")
                        .tint(.primary)
                }
                Button { showingAbout = true } label: {
                    Label("About App", systemImage: "info.circle")
                        .tint(.primary)
                }
            }

            Section("Info") {
                LabeledContent("Version", value: viewModel.version)
                LabeledContent("Build", value: viewModel.build)
            }

            Section {
                VStack(spacing: 4) {
                    Text("Notes App")
                        .font(.footnote.weight(.semibold))
                    Text("Licensed under the MIT License")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showingPrivacyPolicy) {
            NavigationStack { PrivacyPolicyView() }
        }
        .sheet(isPresented: $showingAbout) {
            NavigationStack { AboutAppView() }
        }
        .alert("Rate App", isPresented: $showingRateAlert) {
            Button("Not Now", role: .cancel) { }
            Button("Rate") { }
        } message: {
            Text("If you enjoy using Notes, would you mind taking a moment to rate it?")
        }
    }
}
