#if !os(Windows)

    @_spi(Syscall) public import Kernel_Completion
    public import IO_Kernel_Test_Support
    import IO_Kernel_Events
    import Synchronizer_Blocking
    #if os(Linux)
        import Linux_Test_Support
    #endif

    extension IO where Capabilities == Basic.Capabilities {

        /// Completions where the kernel has io_uring, readiness events elsewhere.
        public static func preferred() throws(Basic.Error) -> IO<Basic.Capabilities> {
            #if os(Linux)
                if Linux.Kernel.IO.Uring.isSupported {
                    do throws(Kernel::Kernel.Completion.Error) {
                        return try Self.completions()
                    } catch {
                        throw Basic.Error(Kernel.Completion.Failure.kernel(error))
                    }
                }
            #endif
            do throws(Kernel.Event.Failure) {
                return try Self.events()
            } catch {
                throw Basic.Error(error)
            }
        }
    }

    extension Kernel::Kernel.Completion {

        public final class Fake: @unchecked Sendable {

            private let sync: Synchronizer.Blocking<1> = .init()

            private var _submissions: [Kernel::Kernel.Completion.Submission] = []
            private var _completions: [Kernel::Kernel.Completion.Event] = []
            private var _flushes: Int = 0
            private var _isClosed: Bool = false
            private var _reply: (@Sendable (Kernel::Kernel.Completion.Submission) -> Kernel::Kernel.Completion.Event?)? = nil
            private var _response: (@Sendable (Kernel::Kernel.Completion.Submission) -> [Kernel::Kernel.Completion.Event])? = nil
            private var _started: Bool = true
            private var _submitFailure: Kernel::Kernel.Completion.Error? = nil

            public init() {}
        }
    }

    extension Kernel::Kernel.Completion.Fake {

        public func hold() {
            sync.synchronize { _started = false }
        }

        public func start() {
            sync.synchronize { _started = true }
            sync.broadcast()
        }

        public var reply: (@Sendable (Kernel::Kernel.Completion.Submission) -> Kernel::Kernel.Completion.Event?)?
        {
            get { sync.synchronize { _reply } }
            set { sync.synchronize { _reply = newValue } }
        }

        public var response: (@Sendable (Kernel::Kernel.Completion.Submission) -> [Kernel::Kernel.Completion.Event])?
        {
            get { sync.synchronize { _response } }
            set { sync.synchronize { _response = newValue } }
        }

        /// Rejects the next submission with `error`; that submission is not recorded.
        package func reject(with error: Kernel::Kernel.Completion.Error) {
            sync.synchronize { _submitFailure = error }
        }

        public var submissions: [Kernel::Kernel.Completion.Submission] {
            sync.synchronize { _submissions }
        }

        public var flushes: Int {
            sync.synchronize { _flushes }
        }

        public var isClosed: Bool {
            sync.synchronize { _isClosed }
        }

        public func wait(
            for count: Kernel::Kernel.Completion.Submission.Count,
            timeout: Swift.Duration = .seconds(5)
        ) -> Bool {
            let deadline = ContinuousClock.now.advanced(by: timeout)
            sync.lock()
            defer { sync.unlock() }
            while _submissions.count < Int(clamping: count) {
                let remaining = ContinuousClock.now.duration(to: deadline)
                guard remaining > .zero else { return false }
                _ = sync.wait(condition: 0, timeout: remaining)
            }
            return true
        }

        public func closed(
            timeout: Swift.Duration = .seconds(5)
        ) -> Bool {
            let deadline = ContinuousClock.now.advanced(by: timeout)
            sync.lock()
            defer { sync.unlock() }
            while !_isClosed {
                let remaining = ContinuousClock.now.duration(to: deadline)
                guard remaining > .zero else { return false }
                _ = sync.wait(condition: 0, timeout: remaining)
            }
            return true
        }

        func recordSubmission(
            _ submission: Kernel::Kernel.Completion.Submission
        ) throws(Kernel::Kernel.Completion.Error) {
            let failure: Kernel::Kernel.Completion.Error? = sync.synchronize {
                if let failure = _submitFailure {
                    _submitFailure = nil
                    return failure
                }
                _submissions.append(submission)
                if let respond = _response {
                    _completions.append(contentsOf: respond(submission))
                } else if let respond = _reply, let event = respond(submission) {
                    _completions.append(event)
                }
                return nil
            }
            sync.broadcast()
            if let failure {
                throw failure
            }
        }

        func drainCompletions(
            _ visit: (Kernel::Kernel.Completion.Event) -> Void
        ) -> Kernel::Kernel.Completion.Event.Count {
            sync.lock()
            while !_started && !_isClosed {
                sync.wait(condition: 0)
            }
            let events = _completions
            _completions.removeAll()
            sync.unlock()

            var count: Kernel::Kernel.Completion.Event.Count = .zero
            for event in events {
                visit(event)
                count += .one
            }
            return count
        }

        func recordFlush() -> Kernel::Kernel.Completion.Submission.Count {
            sync.synchronize { _flushes += 1 }
            return .zero
        }

        func recordClose() {
            sync.synchronize {
                _isClosed = true
            }
            sync.broadcast()
        }

        func recordWakeup() {}
    }

    extension Kernel::Kernel.Completion {

        public static func fake(_ backend: Fake) -> Self {
            let driver = Self.Driver(
                submit: { submission, _ throws(Kernel::Kernel.Completion.Error) in
                    try backend.recordSubmission(submission)
                },
                flush: {
                    backend.recordFlush()
                },
                drain: { visit in
                    backend.drainCompletions(visit)
                },
                close: {
                    backend.recordClose()
                }
            )
            let wakeup = Kernel::Kernel.Wakeup.Channel(signal: { backend.recordWakeup() })
            return Kernel::Kernel.Completion(
                driver: consume driver,
                wakeup: wakeup,
                notification: nil,
                capabilities: .init()
            )
        }
    }

    extension Kernel.Completion.Actor {

        public static func fake(
            maxCompletionsPerPoll: Kernel::Kernel.Completion.Event.Count = 256
        ) -> (Kernel.Completion.Actor, Kernel::Kernel.Completion.Fake) {
            let backend = Kernel::Kernel.Completion.Fake()
            backend.hold()
            let actor = Kernel.Completion.Actor(
                kernel: Kernel::Kernel.Completion.fake(backend),
                maxCompletionsPerPoll: maxCompletionsPerPoll
            )
            backend.start()
            return (actor, backend)
        }
    }

#endif
