import Foundation
import Observation

/// Lightweight, generic Store inspired by TCA / Redux.
/// Holds a single state tree and dispatches actions through a reducer.
/// Side effects are modeled as `Effect<Action>` returned from the reducer.
@Observable
@MainActor
final class Store<State, Action> {
    private(set) var state: State
    private let reduce: (inout State, Action) -> Effect<Action>

    init(initialState: State, reducer: @escaping (inout State, Action) -> Effect<Action>) {
        self.state = initialState
        self.reduce = reducer
    }

    func send(_ action: Action) {
        let effect = reduce(&state, action)
        guard let work = effect.work else { return }
        Task { [weak self] in
            if let next = await work() {
                self?.send(next)
            }
        }
    }
}

/// Represents a side effect that may asynchronously produce a follow-up action.
struct Effect<Action> {
    let work: (() async -> Action?)?

    static var none: Effect { Effect(work: nil) }

    static func run(_ operation: @escaping () async -> Action?) -> Effect {
        Effect(work: operation)
    }

    static func fireAndForget(_ operation: @escaping () async -> Void) -> Effect {
        Effect { await operation(); return nil }
    }
}
