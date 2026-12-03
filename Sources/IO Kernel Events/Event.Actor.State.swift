#if !os(Windows)
    extension Kernel.Event.Actor {

        enum State: Sendable {
            case running
            case shuttingDown
        }
    }

#endif
