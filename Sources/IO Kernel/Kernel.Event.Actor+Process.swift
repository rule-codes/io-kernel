#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux)
    @_spi(Syscall) import Kernel

    extension Kernel.Event.Actor {

        public func wait(exit pid: ISO.`9945`.Kernel.Process.ID) async throws(Kernel.Event.Failure) {
            let process: POSIX.Kernel.Process.Descriptor
            do throws(POSIX.Kernel.Process.Descriptor.Error) {
                process = try POSIX.Kernel.Process.Descriptor.create(pid: pid)
            } catch {
                switch error {
                case .create(let code): throw .right(.platform(code))
                case .interrupted: throw .left(.cancelled)
                }
            }
            let descriptor = Kernel.Descriptor(consume process)
            try await wait(on: descriptor, interest: .read)
        }
    }
#endif
