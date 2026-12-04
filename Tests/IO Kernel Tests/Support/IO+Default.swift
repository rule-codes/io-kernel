import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread_Actor

#if os(Linux)
    import Linux_Test_Support
#endif

extension IO where Capabilities == Basic.Capabilities {

    static func `default`() -> IO<Basic.Capabilities> {
        #if os(Linux)
            if Linux.Kernel.IO.Uring.isSupported {
                do throws(Kernel::Kernel.Completion.Error) {
                    return .completions(on: try Kernel.Completion.Actor.shared())
                } catch {}
            }
        #endif
        #if !os(Windows)
            do throws(Kernel.Event.Failure) {
                return .events(on: try Kernel.Event.Actor.shared())
            } catch {}
        #endif
        return .blocking()
    }
}
