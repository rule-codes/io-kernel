#if !os(Windows)
    extension POSIX.Kernel.Event.Actor.Handle {

        /// The actor a handle was bound to, held weakly.
        struct Binding {
            weak var actor: POSIX.Kernel.Event.Actor?
        }
    }

#endif
