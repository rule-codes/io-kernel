#if !os(Windows)
    import Kernel
    import Testing

    @testable import IO_Kernel_Events

    extension Kernel.Event.Actor.RetryDecision {
        @Suite
        struct `Test` {
            @Suite struct `Unit` {}
        }
    }

    extension Kernel.Event.Actor.RetryDecision.Test.Unit {

        @Test
        func `EINTR is classified as retry`() {
            let decision = Kernel.Event.Actor.RetryDecision(
                for: .platform(.EINTR)
            )
            #expect(decision == .retry)
        }

        @Test
        func `ENOMEM yields before retry`() {
            let decision = Kernel.Event.Actor.RetryDecision(
                for: .platform(.ENOMEM)
            )
            #expect(decision == .yieldAndRetry)
        }

        @Test
        func `EAGAIN is classified as retry`() {
            let decision = Kernel.Event.Actor.RetryDecision(
                for: .platform(.EAGAIN)
            )
            #expect(decision == .retry)
        }

        @Test
        func `Unknown platform code halts`() {
            let decision = Kernel.Event.Actor.RetryDecision(
                for: .platform(.posix(Int32(62)))
            )
            #expect(decision == .halt)
        }

        @Test
        func `invalidDescriptor halts`() {
            let decision = Kernel.Event.Actor.RetryDecision(for: .invalidDescriptor)
            #expect(decision == .halt)
        }

        @Test
        func `notRegistered halts`() {
            let decision = Kernel.Event.Actor.RetryDecision(for: .notRegistered)
            #expect(decision == .halt)
        }
    }

#endif
