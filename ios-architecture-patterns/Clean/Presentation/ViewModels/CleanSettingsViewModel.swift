import Foundation
import Observation

struct SettingsItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let type: ItemType

    enum ItemType {
        case navigation
        case action
    }
}

@Observable
final class CleanSettingsViewModel {
    let generalItems: [SettingsItem] = [
        SettingsItem(title: "Privacy Policy", icon: "hand.raised", type: .navigation),
        SettingsItem(title: "Rate App", icon: "star", type: .action),
        SettingsItem(title: "About App", icon: "info.circle", type: .navigation),
    ]

    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
}
