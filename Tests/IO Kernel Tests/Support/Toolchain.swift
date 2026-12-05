import Buffer
import IO_Kernel
import Kernel
import Memory
import Synchronization
import Thread_Actor
enum Toolchain {}

extension Toolchain {

    static var hasTaggedMetadataSIGSEGV: Bool {
        #if compiler(<6.4)
            return true
        #else
            return false
        #endif
    }
}
