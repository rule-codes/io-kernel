#if !os(Windows)

    public import IO_Kernel
    @_spi(Syscall) public import Kernel
    public import Span

    extension Kernel.Event.Actor {

        public func read(
            from fd: borrowing Kernel.Descriptor,
            into output: inout Span<Byte>.Output
        ) async throws(Kernel.Event.Failure) -> Cardinal {
            let registrationID: Kernel.Event.ID = try register(fd)
            while true {
                do throws(Kernel.IO.Read.Error) {
                    return Cardinal(UInt(try Kernel.IO.Read.read(fd, into: &output)))
                } catch .blocking(.wouldBlock) {
                    try await wait(for: registrationID, interest: .read)
                } catch {
                    throw .right(Kernel.Event.Error(error))
                }
            }
        }

        public func write(
            to fd: borrowing Kernel.Descriptor,
            from bytes: Span<Byte>
        ) async throws(Kernel.Event.Failure) -> Cardinal {
            let registrationID: Kernel.Event.ID = try register(fd)
            while true {
                do throws(Kernel.IO.Write.Error) {
                    return Cardinal(UInt(try Kernel.IO.Write.write(fd, from: bytes)))
                } catch .blocking(.wouldBlock) {
                    try await wait(for: registrationID, interest: .write)
                } catch {
                    throw .right(Kernel.Event.Error(error))
                }
            }
        }

        public func ready(
            from fd: borrowing Kernel.Descriptor,
            interest: Kernel.Event.Interest
        ) async throws(Kernel.Event.Failure) {
            let registrationID: Kernel.Event.ID = try register(fd)
            try await wait(for: registrationID, interest: interest)
        }

        public func close(_ fd: consuming Kernel.Descriptor) async {
            deregister(Kernel.Event.ID(descriptor: fd))
            do throws(Kernel.Close.Error) {
                try Kernel.Close.close(consume fd)
            } catch {}
        }
    }

#endif
