#if !os(Windows)
    extension Kernel.Event.Actor.Handle {

        /// The actor a handle was bound to, held weakly.
        struct Binding {
            weak var actor: Kernel.Event.Actor?
        }
    }

#endif
