#if !os(Windows)
    import Synchronization

    extension POSIX.Kernel.Event.Actor {

        /// The actor its executor's tick reaches. The executor's thread runs before the actor's init binds it, and
        /// a wait can end then, so a tick may find it unbound.
        internal final class Handle: Sendable {
            let binding = Mutex<Binding?>(nil)

            init() {}
        }
    }

    extension POSIX.Kernel.Event.Actor.Handle {

        /// The actor: nil while it is not bound yet, `.some(nil)` once it is gone.
        var actor: POSIX.Kernel.Event.Actor?? {
            binding.withLock { bound in bound.map { $0.actor } }
        }

        func bind(_ actor: POSIX.Kernel.Event.Actor) {
            binding.withLock { $0 = Binding(actor: actor) }
        }
    }

#endif
