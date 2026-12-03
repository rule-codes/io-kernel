#if !os(Windows)

    extension Kernel.Event.Actor {

        struct Registration {
            var senders: Senders = Senders()
        }
    }

#endif
