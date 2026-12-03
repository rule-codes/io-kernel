#if !os(Windows)
    extension Kernel.Event.Actor {

        internal final class Handle: @unsafe @unchecked Sendable {
            weak var actor: Kernel.Event.Actor?

            init() {}
        }
    }

#endif
