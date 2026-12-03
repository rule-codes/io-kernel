#if !os(Windows)

    extension Kernel.Completion {

        public enum Failure: Swift.Error, Equatable {

            case cancelled

            case invalidDescriptor

            case tooManyOpen

            case platform(Error::Error.Code)

            case kernel(Kernel.Completion.Error)
        }
    }

    extension Kernel.Descriptor.Duplicate.Error {

        public var completionFailure: Kernel.Completion.Failure {
            switch self {
            case .handle: .invalidDescriptor
            case .tooManyOpen: .tooManyOpen
            case .platform(let e): .platform(e.code)
            }
        }
    }

    extension Error::Error {

        public var completionFailure: Kernel.Completion.Failure {
            .platform(self.code)
        }
    }

#endif
