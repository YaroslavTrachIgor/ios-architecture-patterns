import Foundation
import Observation

@Observable
final class SettingsPresenter: SettingsPresenterInput {
    let version: String
    let build: String

    init(interactor: SettingsInteractorInput) {
        self.version = interactor.getVersion()
        self.build = interactor.getBuild()
    }
}
