#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux)
    @_spi(Syscall) import Kernel
    #if os(Linux)
        import Linux_Kernel
    #else
        import Apple_Darwin_Kernel_Event
    #endif

    extension Kernel.Event.Actor {

        /// Waits until the process `pid` has exited.
        ///
        /// The wait holds no thread: the exit arrives as readiness of a process descriptor, a
        /// pidfd on Linux and a kqueue that holds the process's exit on Darwin. It does not take
        /// the exit status; wait for the process after this returns, which then does not block.
        public func wait(exit pid: ISO.`9945`.Kernel.Process.ID) async throws(Kernel.Event.Failure) {
            #if os(Linux)
                let process: Linux.Kernel.Process.Descriptor
                do throws(Linux.Kernel.Process.Descriptor.Error) {
                    process = try Linux.Kernel.Process.Descriptor.create(pid: pid)
                } catch {
                    switch error {
                    case .create(let code): throw .right(.platform(code))
                    }
                }
            #else
                let process: Darwin.Kernel.Process.Descriptor
                do throws(Darwin.Kernel.Event.Queue.Error) {
                    process = try Darwin.Kernel.Process.Descriptor.create(pid: pid)
                } catch {
                    switch error {
                    case .create(let code), .kevent(let code): throw .right(.platform(code))
                    case .interrupted: throw .left(.cancelled)
                    }
                }
            #endif
            let descriptor = Kernel.Descriptor(consume process)
            try await wait(on: descriptor, interest: .read)
        }
    }
#endif
