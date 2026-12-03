public import Span

extension Basic {

    public struct Capabilities: Sendable {

        public let read:
            @Sendable (
                borrowing Kernel.Descriptor,
                inout Span<Byte>.Output
            ) async throws(Basic.Error) -> Cardinal

        public let write:
            @Sendable (
                borrowing Kernel.Descriptor,
                Span<Byte>
            ) async throws(Basic.Error) -> Cardinal

        public let close: @Sendable (consuming Kernel.Descriptor) async -> Void

        public let ready:
            @Sendable (
                borrowing Kernel.Descriptor,
                Kernel.Event.Interest
            ) async throws(Basic.Error) -> Void

        public init(
            read:
                @Sendable @escaping (
                    borrowing Kernel.Descriptor,
                    inout Span<Byte>.Output
                ) async throws(Basic.Error) -> Cardinal,
            write:
                @Sendable @escaping (
                    borrowing Kernel.Descriptor,
                    Span<Byte>
                ) async throws(Basic.Error) -> Cardinal,
            close: @Sendable @escaping (consuming Kernel.Descriptor) async -> Void,
            ready:
                @Sendable @escaping (
                    borrowing Kernel.Descriptor,
                    Kernel.Event.Interest
                ) async throws(Basic.Error) -> Void
        ) {
            self.read = read
            self.write = write
            self.close = close
            self.ready = ready
        }
    }
}
