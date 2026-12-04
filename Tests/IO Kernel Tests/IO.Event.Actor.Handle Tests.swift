import Buffer
import Memory
import Synchronization
import Thread_Actor
#if !os(Windows)
    import Thread_Executor
    import Kernel
    import Testing

    @testable import IO_Kernel

    extension Kernel.Event.Actor.Handle {
        @Suite
        struct `Test` {
            @Suite struct `Unit` {}
        }
    }

    extension Kernel.Event.Actor.Handle.Test.Unit {

        @Test
        func `a tick before the actor is bound goes on`() {
            let outcome = unsafe Kernel.Thread.Executor.Polling.Outcome(
                actorHandle: Kernel.Event.Actor.Handle(),
                wait: { () throws(Kernel.Event.Driver.Error) in unsafe UnsafeBufferPointer(start: nil, count: 0) }
            )
            guard case .continue = outcome else {
                Issue.record("an unbound handle halted its executor")
                return
            }
        }

        @Test
        func `a tick after the actor is gone halts`() {
            let handle = Kernel.Event.Actor.Handle()
            do {
                let actor = Kernel.Event.Actor(source: Kernel.Event.Fake.make(controller: Kernel.Event.Fake.Controller()))
                handle.bind(actor)
            }
            let outcome = unsafe Kernel.Thread.Executor.Polling.Outcome(
                actorHandle: handle,
                wait: { () throws(Kernel.Event.Driver.Error) in unsafe UnsafeBufferPointer(start: nil, count: 0) }
            )
            guard case .halt = outcome else {
                Issue.record("a handle whose actor is gone kept its executor going")
                return
            }
        }
    }

#endif
