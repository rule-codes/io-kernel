import Buffer
import Kernel
import Memory
import Synchronization
import Thread_Actor
#if !os(Windows)

    import IO_Kernel

    extension Basic.Error {

        package init(_ failure: Kernel.Completion.Failure) {
            switch failure {
            case .cancelled:
                self = .cancelled

            case .invalidDescriptor:
                self = .platform(.EBADF)

            case .tooManyOpen:
                self = .platform(.EMFILE)

            case .platform(let code):
                self = code == Error::Error.Code.EPIPE ? .brokenPipe : .platform(code)

            case .kernel:
                self = .platform(.EIO)
            }
        }
    }

#endif
