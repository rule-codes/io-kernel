import Buffer
import Kernel
import Memory
import Synchronization
import Thread_Actor
#if !os(Windows)
    import IO_Kernel
    import Testing

    extension Kernel.Event {
        @Suite
        struct `Test` {

        }
    }

#endif
