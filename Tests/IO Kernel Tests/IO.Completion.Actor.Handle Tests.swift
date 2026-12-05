import Buffer
import Memory
import Synchronization
import Thread_Actor
#if !os(Windows)
    import Thread_Executor
    import Kernel
    import Kernel_Completion
    import Testing

    @testable import IO_Kernel

    extension Kernel.Completion.Actor.Handle {
        @Suite
        struct `Test` {
            @Suite struct `Unit` {}
        }
    }

    extension Kernel.Completion.Actor.Handle.Test.Unit {

        @Test
        func `a tick before the actor is bound goes on`() {
            let outcome = unsafe Kernel.Thread.Executor.Completion.Outcome(
                actorHandle: Kernel.Completion.Actor.Handle(),
                wait: { () throws(Kernel.Completion.Error) in unsafe UnsafeBufferPointer(start: nil, count: 0) }
            )
            guard case .continue = outcome else {
                Issue.record("an unbound handle halted its executor")
                return
            }
        }
    }

#endif
