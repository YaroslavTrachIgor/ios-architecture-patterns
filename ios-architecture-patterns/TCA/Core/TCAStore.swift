import Observation

@Observable
final class TCAStore<State, Action> {
    private(set) var state: State
    private let reduce: (inout State, Action) -> Void

    init(state: State, reduce: @escaping (inout State, Action) -> Void) {
        self.state = state
        self.reduce = reduce
    }

    func send(_ action: Action) {
        reduce(&state, action)
    }
}
