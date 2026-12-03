#if !os(Windows)

    public import IO_Kernel_Completions

    extension Basic.Error {

        @usableFromInline
        package init(_ failure: Kernel.Completion.Failure) {
            switch failure {
            case .cancelled:
                self = .cancelled

            case .invalidDescriptor:
                self = .platform(.EBADF)

            case .tooManyOpen:
                self = .platform(.EMFILE)

            case .platform(let code):
                self = code == Error::Error.Code.EPIPE ? .brokenPipe : .platform(code)

            case .kernel:
                self = .platform(.EIO)
            }
        }
    }

#endif
