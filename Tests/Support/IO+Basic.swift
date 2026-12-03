public import Span

extension IO where Capabilities == Basic.Capabilities {

    @inlinable
    public func read(
        from fd: borrowing Kernel::Kernel.Descriptor,
        into output: inout Span<Byte>.Output
    ) async throws(Basic.Error) -> Cardinal {
        try await capabilities.read(fd, &output)
    }

    @inlinable
    public func write(
        to fd: borrowing Kernel::Kernel.Descriptor,
        from bytes: Span<Byte>
    ) async throws(Basic.Error) -> Cardinal {
        try await capabilities.write(fd, bytes)
    }

    @inlinable
    public func close(_ fd: consuming Kernel::Kernel.Descriptor) async {
        await capabilities.close(consume fd)
    }

    @inlinable
    public func ready(
        from fd: borrowing Kernel::Kernel.Descriptor,
        interest: Kernel::Kernel.Event.Interest
    ) async throws(Basic.Error) {
        try await capabilities.ready(fd, interest)
    }

    @inlinable
    public var unownedExecutor: UnownedSerialExecutor {
        unsafe runner.executor()
    }
}

extension IO where Capabilities == Basic.Capabilities {

    public func read(
        from fd: borrowing Kernel::Kernel.Descriptor,
        into buffer: UnsafeMutableRawBufferPointer
    ) async throws(Basic.Error) -> Cardinal {
        var output = unsafe Span<Byte>.Output(
            buffer: buffer.assumingMemoryBound(to: Byte.self),
            initializedCount: 0
        )
        return try await read(from: fd, into: &output)
    }

    public func write(
        to fd: borrowing Kernel::Kernel.Descriptor,
        from buffer: UnsafeRawBufferPointer
    ) async throws(Basic.Error) -> Cardinal {
        try await write(to: fd, from: unsafe Span<Byte>(_unsafeBytes: buffer))
    }
}
