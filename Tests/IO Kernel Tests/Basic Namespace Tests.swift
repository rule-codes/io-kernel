import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Testing
import Thread_Actor

enum `Basic Tests` {}

extension `Basic Tests` {
    @Suite(.timeLimit(.minutes(1)))
    struct `Test` {
        @Suite struct `Unit` {}
        @Suite struct `Edge Case` {}
        @Suite struct `Integration` {}
        @Suite(.serialized) struct `Performance` {}
    }
}

extension `Basic Tests`.`Test`.Unit {
    @Test
    func `Basic namespace exists`() {

    }
}
