import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Testing
import Thread_Actor

enum `Basic.Error Tests` {}

extension `Basic.Error Tests` {
    @Suite struct `Test` {
        @Suite struct `Unit` {}
    }
}

extension `Basic.Error Tests`.`Test`.Unit {
    @Test
    func `broken pipe kernel errors map to the domain error`() {
        #if os(Windows)
            let read: Kernel.IO.Read.Error = .platform(.init(code: .Windows.ERROR_BROKEN_PIPE))
            let write: Kernel.IO.Write.Error = .platform(.init(code: .Windows.ERROR_BROKEN_PIPE))
        #else
            let read: Kernel.IO.Read.Error = .platform(.init(code: .EPIPE))
            let write: Kernel.IO.Write.Error = .platform(.init(code: .EPIPE))
        #endif

        #expect(Basic.Error(read) == .brokenPipe)
        #expect(Basic.Error(write) == .brokenPipe)
    }
}
