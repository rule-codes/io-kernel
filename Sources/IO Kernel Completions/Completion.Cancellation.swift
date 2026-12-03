import Synchronization

extension Kernel.Completion {

    public final class Cancellation: Sendable {
        private let _value = Atomic<Bool>(false)

        public init() {}

        deinit {}
    }
}

extension Kernel.Completion.Cancellation {

    public func set() {
        _value.store(true, ordering: .releasing)
    }

    public var isSet: Bool {
        _value.load(ordering: .acquiring)
    }
}
