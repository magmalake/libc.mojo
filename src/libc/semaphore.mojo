"""Named semaphores: semaphore.h."""

from std.ffi import CStringSpan, c_int, external_call

comptime SemPtr = Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]
"""C's `sem_t *`."""


@inline(.always)
def sem_open[
    *Ts: TrivialRegisterPassable
](name: CStringSpan[_], flags: c_int, *args: *Ts) -> SemPtr:
    """`sem_open(3)`. Variadic after `flags`: with `O_CREAT`, the mode and the
    first value, each a `c_int`. It failed if the address is 0 on Linux
    (`None`) or -1 on macOS (`SEM_FAILED`)."""
    return external_call["sem_open", SemPtr, num_fixed_args=2](
        name, flags, *args
    )


@inline(.always)
def sem_close(sem: SemPtr) -> c_int:
    return external_call["sem_close", c_int](sem)


@inline(.always)
def sem_post(sem: SemPtr) -> c_int:
    return external_call["sem_post", c_int](sem)


@inline(.always)
def sem_trywait(sem: SemPtr) -> c_int:
    """`sem_trywait(3)`. Returns -1 if the semaphore is at 0."""
    return external_call["sem_trywait", c_int](sem)


@inline(.always)
def sem_unlink(name: CStringSpan[_]) -> c_int:
    return external_call["sem_unlink", c_int](name)
