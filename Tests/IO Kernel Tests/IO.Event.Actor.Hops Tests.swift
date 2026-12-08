#if !os(Windows)
    @_spi(Syscall) import Kernel
    import Testing

    @testable import IO_Kernel

    extension Kernel.Event.Actor {

        /// Writes one byte to `descriptor`, on the actor.
        func put(_ descriptor: borrowing Kernel.Descriptor) throws(Kernel.IO.Write.Error) {
            let byte = UnsafeMutableRawBufferPointer.allocate(byteCount: 1, alignment: 1)
            defer { unsafe byte.deallocate() }
            unsafe byte[0] = 0x42
            _ = unsafe try Kernel.IO.Write.write(descriptor, from: UnsafeRawBufferPointer(byte))
        }

        /// Reads one byte from `descriptor`, on the actor.
        func take(_ descriptor: borrowing Kernel.Descriptor) throws(Kernel.IO.Read.Error) {
            let byte = UnsafeMutableRawBufferPointer.allocate(byteCount: 1, alignment: 1)
            defer { unsafe byte.deallocate() }
            _ = unsafe try Kernel.IO.Read.read(descriptor, into: byte)
        }

        /// Runs `count` rounds of one write and one read in one hop: the actor lends itself to the loop.
        func rounds(
            _ count: Int,
            write: borrowing Kernel.Descriptor,
            read: borrowing Kernel.Descriptor
        ) throws(Kernel.IO.Write.Error) {
            for _ in 0..<count {
                try put(write)
                do throws(Kernel.IO.Read.Error) { try take(read) } catch { return }
            }
        }
    }

    extension Kernel.Event.Actor {
        @Suite(.serialized)
        struct Performance {}
    }

    extension Kernel.Event.Actor.Performance {

        #if !DEBUG
            /// rule-codes/Issues#132: a pipe round of one write and one read costs a hop when each operation is a call to
            /// the actor (the optimizer merges the two calls of a round into one), and one hop for all rounds when the
            /// actor lends itself. Counted in a release build, where the counts are ceilings.
            @Test(.timeLimit(.minutes(1)))
            func `a pipe round is a hop per operation, and the lent form is one hop`() async throws {
                let actor = try Kernel.Event.Actor()
                let pipe = try Kernel.Pipe.pipe()
                let rounds = 20_000

                let before = actor.hops
                for _ in 0..<rounds {
                    try await actor.put(pipe.write)
                    try await actor.take(pipe.read)
                }
                let perOperation = actor.hops.subtract.saturating(before)

                let middle = actor.hops
                try await actor.rounds(rounds, write: pipe.write, read: pipe.read)
                let lent = actor.hops.subtract.saturating(middle)

                #expect(lent <= 1)
                #expect(perOperation > 1)
                #expect(perOperation <= Cardinal(UInt(rounds)))
                await actor.shutdown()
            }
        #endif
    }
#endif
