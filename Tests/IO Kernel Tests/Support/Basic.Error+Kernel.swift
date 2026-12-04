import Kernel

extension Basic.Error {

    @usableFromInline
    package init(_ error: Kernel.IO.Read.Error) {
        let brokenPipe: Error::Error.Code
        #if os(Windows)
            brokenPipe = .Windows.ERROR_BROKEN_PIPE
        #else
            brokenPipe = .EPIPE
        #endif
        self = error.code == brokenPipe ? .brokenPipe : .platform(error.code)
    }
}

extension Basic.Error {

    @usableFromInline
    package init(_ error: Kernel.IO.Write.Error) {
        let brokenPipe: Error::Error.Code
        #if os(Windows)
            brokenPipe = .Windows.ERROR_BROKEN_PIPE
        #else
            brokenPipe = .EPIPE
        #endif
        self = error.code == brokenPipe ? .brokenPipe : .platform(error.code)
    }
}
