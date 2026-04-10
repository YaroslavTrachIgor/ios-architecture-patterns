import Foundation

// MARK: - View → Presenter

protocol SettingsPresenterInput: AnyObject {
    var version: String { get }
    var build: String { get }
}

// MARK: - Presenter → Interactor

protocol SettingsInteractorInput: AnyObject {
    func getVersion() -> String
    func getBuild() -> String
}
