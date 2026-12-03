#if !os(Windows)

    extension Kernel.Completion.Actor {

        internal final class Handle: @unsafe @unchecked Sendable {
            weak var actor: Kernel.Completion.Actor?

            init() {}
        }
    }

#endif
