import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread_Actor
extension Basic {

    enum Error: Swift.Error, Equatable {

        case brokenPipe

        case timeout

        case cancelled

        case shutdown

        case platform(Error::Error.Code)
    }
}
