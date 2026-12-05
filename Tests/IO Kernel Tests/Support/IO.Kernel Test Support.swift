import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread_Actor

extension IO.Runner {

    static var unimplemented: IO.Runner {
        unsafe IO.Runner(
            executor: { fatalError("IO.Runner.unimplemented.executor() was called") },
            shutdown: { fatalError("IO.Runner.unimplemented.shutdown() was called") }
        )
    }
}

extension IO {

    init(capabilities: Capabilities) {
        self.init(capabilities: capabilities, runner: .unimplemented)
    }
}
