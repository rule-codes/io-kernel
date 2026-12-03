#if !os(Windows)

    public import IO_Kernel
    public import Kernel
    import Memory
    public import Span

    extension Kernel.Completion.Actor {

        public func read(
            from fd: borrowing Kernel.Descriptor,
            into output: inout Span<Byte>.Output
        ) async throws(Kernel.Completion.Failure) -> Int {
            guard output.freeCapacity > 0 else { return 0 }
            return try await unsafe output.withUnsafeMutableBufferPointer {
                buffer,
                initializedCount async throws(Kernel.Completion.Failure) -> Int in
                guard let base = unsafe buffer.baseAddress else {
                    preconditionFailure("an output span with free capacity has a base address")
                }
                let descriptor: Kernel.Descriptor
                do throws(Kernel.Descriptor.Duplicate.Error) {
                    descriptor = try Kernel.Descriptor.Duplicate.duplicate(fd)
                } catch {
                    throw error.completionFailure
                }
                let address = unsafe Memory.Address(base + initializedCount)
                let length = Memory.Address.Count(UInt(buffer.count - initializedCount))
                let count = try await submit(
                    .read(address: address, length: length, offset: nil),
                    descriptor: consume descriptor
                ) { event throws(Kernel.Completion.Failure) in
                    if let error = event.result.failure { throw error.completionFailure }
                    guard let value = event.result.value else {
                        preconditionFailure("a completion without a failure carries a value")
                    }
                    return Int(value)
                }
                initializedCount += count
                return count
            }
        }

        public func write(
            to fd: borrowing Kernel.Descriptor,
            from bytes: Span<Byte>
        ) async throws(Kernel.Completion.Failure) -> Int {
            guard !bytes.isEmpty else { return 0 }
            return try await unsafe bytes.withUnsafeBufferPointer {
                buffer async throws(Kernel.Completion.Failure) -> Int in
                guard let base = unsafe buffer.baseAddress else {
                    preconditionFailure("a span with elements has a base address")
                }
                let descriptor: Kernel.Descriptor
                do throws(Kernel.Descriptor.Duplicate.Error) {
                    descriptor = try Kernel.Descriptor.Duplicate.duplicate(fd)
                } catch {
                    throw error.completionFailure
                }
                let address = unsafe Memory.Address(base)
                let length = Memory.Address.Count(UInt(buffer.count))
                return try await submit(
                    .write(address: address, length: length, offset: nil),
                    descriptor: consume descriptor
                ) { event throws(Kernel.Completion.Failure) in
                    if let error = event.result.failure { throw error.completionFailure }
                    guard let value = event.result.value else {
                        preconditionFailure("a completion without a failure carries a value")
                    }
                    return Int(value)
                }
            }
        }

        public func close(_ fd: consuming Kernel.Descriptor) async {
            do throws(Kernel.Close.Error) {
                try Kernel.Close.close(consume fd)
            } catch {

            }
        }

        public func ready(
            from fd: borrowing Kernel.Descriptor,
            interest: Kernel.Event.Interest
        ) async throws(Kernel.Completion.Failure) {
            let descriptor: Kernel.Descriptor?
            do throws(Kernel.Descriptor.Duplicate.Error) {
                descriptor = try Kernel.Descriptor.Duplicate.duplicate(fd)
            } catch {
                throw error.completionFailure
            }

            _ = try await submit(
                .readiness(events: interest),
                descriptor: consume descriptor
            ) { event throws(Kernel.Completion.Failure) in
                if let error = event.result.failure { throw error.completionFailure }
            }
        }
    }

#endif
