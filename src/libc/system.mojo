"""The machine and its settings: unistd.h, sys/utsname.h, sys/auxv.h and
sys/sysctl.h."""

from std.ffi import CStringSpan, c_int, c_long, c_size_t, c_ulong, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def gethostname[T: AnyType, //](name: MutPointer[T, _], len: c_size_t) -> c_int:
    return external_call["gethostname", c_int](name, len)


@inline(.always)
def sysconf(name: c_int) -> c_long:
    return external_call["sysconf", c_long](name)


@inline(.always)
def getauxval(type: c_ulong) -> c_ulong:
    """`getauxval(3)`, Linux only."""
    comptime assert CompilationTarget.is_linux(), "getauxval is only on Linux"
    return external_call["getauxval", c_ulong](type)


@inline(.always)
def sysctlbyname[
    T: AnyType, S: AnyType, //
](
    name: CStringSpan[_], old: MutPointer[T, _], old_size: MutPointer[S, _]
) -> c_int:
    """`sysctlbyname(3)`, macOS only: reads a value. `old_size` is a `size_t`:
    the room in `old`, then the size written. `old` can't be NULL here: the
    standard library declares a plain pointer."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "sysctlbyname is only on macOS"
    return external_call["sysctlbyname", c_int](
        name,
        old,
        old_size,
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
        c_size_t(0),
    )


@inline(.always)
def uname[T: AnyType, //](name: MutPointer[T, _]) -> c_int:
    """`uname(2)`. `name` is a `struct utsname`: 6 fields of 65 bytes on Linux,
    and 5 of 256 on macOS."""
    return external_call["uname", c_int](name)
