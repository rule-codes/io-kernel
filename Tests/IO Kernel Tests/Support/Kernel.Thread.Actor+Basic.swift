import Buffer
import IO_Kernel
import Kernel
import Memory
import Span
import Synchronization
import Thread_Actor

extension Kernel.Thread.Actor {

    func read(
        from descriptor: borrowing Kernel.Descriptor,
        into output: inout Span<Byte>.Output
    ) throws(Basic.Error) -> Cardinal {
        do throws(Kernel.IO.Read.Error) {
            return Cardinal(UInt(try Kernel.IO.Read.read(descriptor, into: &output)))
        } catch {
            throw Basic.Error(error)
        }
    }

    func write(
        to descriptor: borrowing Kernel.Descriptor,
        from bytes: Span<Byte>
    ) throws(Basic.Error) -> Cardinal {
        do throws(Kernel.IO.Write.Error) {
            return Cardinal(UInt(try Kernel.IO.Write.write(descriptor, from: bytes)))
        } catch {
            throw Basic.Error(error)
        }
    }

    func close(_ descriptor: consuming Kernel.Descriptor) {
        do throws(Kernel.Close.Error) {
            try Kernel.Close.close(consume descriptor)
        } catch {

        }
    }

    var id: Kernel.Thread.ID { Kernel.Thread.ID.current }
}
