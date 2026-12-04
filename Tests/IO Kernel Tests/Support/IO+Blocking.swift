import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread_Actor
import Thread_Executor

extension IO where Capabilities == Basic.Capabilities {

    static func blocking() -> IO<Basic.Capabilities> {
        blocking(on: Basic._sharedBlockingExecutors.next())
    }

    static func blocking(on executor: Kernel::Kernel.Thread.Executor) -> IO<Basic.Capabilities> {
        let actor = Kernel::Kernel.Thread.Actor(executor: executor)
        let capabilities = Basic.Capabilities(
            read: { fd, buf throws(Basic.Error) -> Cardinal in
                try await actor.read(from: fd, into: &buf)
            },
            write: { fd, buf throws(Basic.Error) -> Cardinal in
                try await actor.write(to: fd, from: buf)
            },
            close: { fd in
                await actor.close(consume fd)
            },
            ready: { _, _ throws(Basic.Error) in

            }
        )
        let runner = unsafe Self.Runner(
            executor: { unsafe actor.unownedExecutor },
            shutdown: {

            }
        )
        return IO(capabilities: capabilities, runner: runner)
    }
}

extension Basic {

    internal static let _sharedBlockingExecutors: Kernel::Kernel.Thread.Executor.Sharded = .init()
}
