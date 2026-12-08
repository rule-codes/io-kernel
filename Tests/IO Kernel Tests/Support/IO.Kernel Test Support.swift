import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread

extension IO.Runner {

    static var unimplemented: IO.Runner {
        IO.Runner(
            actor: Unimplemented.shared,
            shutdown: { fatalError("IO.Runner.unimplemented.shutdown() was called") }
        )
    }
}

extension IO {

    init(capabilities: Capabilities) {
        self.init(capabilities: capabilities, runner: .unimplemented)
    }
}

private actor Unimplemented {
    static let shared = Unimplemented()

    nonisolated var unownedExecutor: UnownedSerialExecutor {
        fatalError("IO.Runner.unimplemented.actor was used")
    }
}
