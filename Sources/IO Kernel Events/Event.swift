#if !os(Windows)
    @_exported public import Kernel
#endif

#if !os(Windows)
    public import Either
    public import Async_Lifecycle

    extension Kernel.Event {

        public typealias Failure = Either<Async.Lifecycle.Error, Kernel.Event.Error>
    }

#endif
