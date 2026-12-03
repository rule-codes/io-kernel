#if !os(Windows)
    extension Kernel.Completion.Actor.Handle {

        /// The actor a handle was bound to, held weakly.
        struct Binding {
            weak var actor: Kernel.Completion.Actor?
        }
    }

#endif
