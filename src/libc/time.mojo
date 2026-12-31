"""Clocks and sleeping: time.h, sys/time.h and unistd.h."""

from std.ffi import c_int, c_long, c_uint, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def clock_gettime[T: AnyType, //](clock: c_int, ts: MutPointer[T, _]) -> c_int:
    """`clock_gettime(2)`. `ts` is two 64-bit integers: seconds, then
    nanoseconds."""
    return external_call["clock_gettime", c_int](clock, ts)


@inline(.always)
def nanosleep[T: AnyType, //](req: ImmPointer[T, _]) -> c_int:
    """`nanosleep(2)`, without the time left if a signal cuts it short."""
    return external_call["nanosleep", c_int](
        req, Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None)
    )


@inline(.always)
def nanosleep[
    T: AnyType, R: AnyType, //
](req: ImmPointer[T, _], rem: MutPointer[R, _]) -> c_int:
    return external_call["nanosleep", c_int](req, Optional(rem))


@inline(.always)
def usleep(microseconds: c_uint) -> c_int:
    return external_call["usleep", c_int](microseconds)


@inline(.always)
def time() -> c_long:
    """`time(2)`: the seconds since 1970."""
    return external_call["time", c_long](
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None)
    )


@inline(.always)
def clock_gettime_nsec_np(clock: c_int) -> UInt64:
    """`clock_gettime_nsec_np(3)`, macOS only: a clock, in nanoseconds."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "clock_gettime_nsec_np is only on macOS"
    return external_call["clock_gettime_nsec_np", UInt64](clock)


@inline(.always)
def setitimer[T: AnyType, //](which: c_int, new: ImmPointer[T, _]) -> c_int:
    """`setitimer(2)`, without the previous setting. `new` is a `struct itimerval`:
    the interval, then the first expiry, each 16 bytes of seconds and
    microseconds."""
    return external_call["setitimer", c_int](
        which,
        new,
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def setitimer[
    T: AnyType, O: AnyType, //
](which: c_int, new: ImmPointer[T, _], old: MutPointer[O, _]) -> c_int:
    return external_call["setitimer", c_int](which, new, Optional(old))
