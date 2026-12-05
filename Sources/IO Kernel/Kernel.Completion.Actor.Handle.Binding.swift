#if !os(Windows)
    extension POSIX.Kernel.Completion.Actor.Handle {

        /// The actor a handle was bound to, held weakly.
        struct Binding {
            weak var actor: POSIX.Kernel.Completion.Actor?
        }
    }

#endif
