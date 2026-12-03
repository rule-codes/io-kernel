import Kernel

extension IO where Capabilities == Basic.Capabilities {

    public static func `default`() -> IO<Basic.Capabilities> {
        #if os(Linux)
            if Kernel::Kernel.IO.Uring.isSupported {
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
