"""The error of the last call: errno.h."""

from std.ffi import c_int, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def errno_location() -> MutPointer[c_int, MutUnsafeUntrackedOrigin]:
    """Where this thread's `errno` is: `__errno_location` on Linux and `__error`
    on macOS. The standard library's `std.ffi.get_errno` reads it too."""
    comptime if CompilationTarget.is_linux():
        return external_call[
            "__errno_location", MutPointer[c_int, MutUnsafeUntrackedOrigin]
        ]()
    else:
        return external_call[
            "__error", MutPointer[c_int, MutUnsafeUntrackedOrigin]
        ]()
