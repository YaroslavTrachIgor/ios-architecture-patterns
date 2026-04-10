import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            Text("""
            Privacy Policy

            Last updated: January 1, 2025

            This application does not collect, store, or transmit any personal \
            data to external servers. All notes are stored locally on your device \
            using SwiftData.

            Your privacy is important to us. Since all data remains on your \
            device, you have full control over your information.

            If you have any questions about this Privacy Policy, please contact us.
            """)
            .padding()
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
    }
}

struct AboutAppView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "note.text")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("Notes App")
                .font(.title.bold())
            Text("A simple notes application built to demonstrate iOS architecture patterns.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Spacer()
            Text("Built with SwiftUI & SwiftData")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
    }
}
