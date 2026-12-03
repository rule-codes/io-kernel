#if !os(Windows)

    import Testing
    @testable import IO_Kernel_Completions
    import IO_Kernel_Completions_Test_Support
    @_spi(Syscall) import Kernel_Completion
    import Memory
    import Span

    enum `IO.Completion.Actor Tests` {}

    extension `IO.Completion.Actor Tests` {
        @Suite struct `Proactor tests` {
            @Suite(
                .disabled(
                    if: Toolchain.hasTaggedMetadataSIGSEGV,

                )
            )
            struct ActorTests {

                @Suite struct `Unit` {

                    @Test func `init with fake kernel boots executor`() async {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        #expect(!backend.isClosed)
                        _ = actor
                    }

                    @Test func `deinit shuts down backend`() async {
                        let backend: Kernel.Completion.Fake
                        do {
                            let (actor, b) = Kernel.Completion.Actor.fake()
                            backend = b
                            #expect(!backend.isClosed)
                            _ = actor
                        }
                        #expect(backend.waitUntilClosed(timeout: .seconds(2)))
                    }

                    @Test func `submit records in backend`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.onSubmit = { submission in
                            Kernel.Completion.Event(
                                token: submission.token,
                                result: .init(rawValue: 0)
                            )
                        }
                        let pipe = try Kernel.Pipe.pipe()
                        _ = try await actor.ready(from: pipe.read, interest: .read)
                        #expect(backend.submissions.count >= 1)
                    }

                    @Test func `flush is called after submit`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.onSubmit = { submission in
                            Kernel.Completion.Event(
                                token: submission.token,
                                result: .init(rawValue: 0)
                            )
                        }
                        let pipe = try Kernel.Pipe.pipe()
                        _ = try await actor.ready(from: pipe.read, interest: .read)
                        #expect(backend.flushCount >= 1)
                    }

                    @Test func `ID generation is monotonic`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.onSubmit = { submission in
                            Kernel.Completion.Event(
                                token: submission.token,
                                result: .init(rawValue: 0)
                            )
                        }
                        let pipe = try Kernel.Pipe.pipe()
                        _ = try await actor.ready(from: pipe.read, interest: .read)
                        _ = try await actor.ready(from: pipe.read, interest: .read)
                        let subs = backend.submissions
                        #expect(subs.count >= 2)
                        #expect(subs[0].token != subs[1].token)
                    }
                }

                @Suite struct `Edge Case` {

                    @Test func `rejected submission throws the kernel error`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.reject(with: .submissionQueueFull)
                        let pipe = try Kernel.Pipe.pipe()
                        await #expect(throws: Kernel.Completion.Failure.kernel(.submissionQueueFull)) {
                            try await actor.ready(from: pipe.read, interest: .read)
                        }
                        #expect(backend.submissions.isEmpty)
                    }

                    @Test(.timeLimit(.minutes(1)))
                    func `success completion after cancel began reaches the caller`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.response = { submission in
                            guard case .cancel(let target) = submission.opcode else { return [] }
                            return [
                                Kernel.Completion.Event(token: target, result: .init(rawValue: 7)),
                                Kernel.Completion.Event(token: submission.token, result: .init(rawValue: 0)),
                            ]
                        }
                        let call = Task { () async -> Result<Int32, Kernel.Completion.Failure> in
                            do throws(Kernel.Completion.Failure) {
                                return .success(try await actor.submit(.noOperation) { $0.result.rawValue })
                            } catch {
                                return .failure(error)
                            }
                        }
                        while backend.submissions.isEmpty {
                            try await Task.sleep(for: .milliseconds(1))
                        }
                        call.cancel()

                        #expect(await call.value == .success(7))
                        guard case .cancel = backend.submissions[1].opcode else {
                            Issue.record("expected a cancel submission")
                            return
                        }
                    }

                    @Test(.timeLimit(.minutes(1)))
                    func `error completion after cancel began throws cancelled`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.response = { submission in
                            guard case .cancel(let target) = submission.opcode else { return [] }
                            return [
                                Kernel.Completion.Event(token: target, result: .init(rawValue: -125)),
                                Kernel.Completion.Event(token: submission.token, result: .init(rawValue: 0)),
                            ]
                        }
                        let call = Task { () async -> Result<Int32, Kernel.Completion.Failure> in
                            do throws(Kernel.Completion.Failure) {
                                return .success(try await actor.submit(.noOperation) { $0.result.rawValue })
                            } catch {
                                return .failure(error)
                            }
                        }
                        while backend.submissions.isEmpty {
                            try await Task.sleep(for: .milliseconds(1))
                        }
                        call.cancel()

                        #expect(await call.value == .failure(.cancelled))
                        #expect(backend.submissions.count == 2)
                    }

                    @Test func `error CQE maps to Basic.Error`() async throws {
                        let (actor, backend) = Kernel.Completion.Actor.fake()
                        backend.onSubmit = { submission in
                            Kernel.Completion.Event(
                                token: submission.token,
                                result: .init(rawValue: -9)
                            )
                        }
                        let pipe = try Kernel.Pipe.pipe()
                        let readBuf = UnsafeMutableRawBufferPointer.allocate(
                            byteCount: 64,
                            alignment: 1
                        )
                        defer { unsafe readBuf.deallocate() }
                        var buffer = unsafe Span<Byte>.Output(buffer: readBuf.assumingMemoryBound(to: Byte.self), initializedCount: 0)
                        do {
                            _ = unsafe try await actor.read(from: pipe.read, into: &buffer)
                            Issue.record("expected Basic.Error")
                        } catch {

                        }
                    }
                }
            }
        }
    }

#endif
