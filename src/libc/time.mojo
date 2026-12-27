"""Clocks and sleeping: time.h and unistd.h."""

from std.ffi import c_int, c_long, c_uint, external_call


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
