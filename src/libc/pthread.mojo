"""Threads: pthread.h.

Attributes, mutexes and condition variables are buffers of the platform's
size: 64 bytes hold any of them on Linux and macOS.
"""

from std.ffi import c_int, c_size_t, c_uint, external_call
from std.sys.info import CompilationTarget

from .types import pthread_key_t, pthread_t

comptime ThreadArg = MutPointer[UInt8, MutUnsafeUntrackedOrigin]
"""C's `void *`, as a thread takes and returns it."""
comptime StartRoutine = def(ThreadArg) thin -> ThreadArg
comptime KeyDestructor = def(ThreadArg) thin -> None


@inline(.always)
def pthread_create(
    thread: MutPointer[pthread_t, _], start: StartRoutine, arg: ThreadArg
) -> c_int:
    """`pthread_create(3)` with default attributes."""
    return external_call["pthread_create", c_int](
        thread, Optional[ThreadArg](None), start, arg
    )


@inline(.always)
def pthread_create[
    T: AnyType, //
](
    thread: MutPointer[pthread_t, _],
    attr: ImmPointer[T, _],
    start: StartRoutine,
    arg: ThreadArg,
) -> c_int:
    return external_call["pthread_create", c_int](
        thread, Optional(attr), start, arg
    )


@inline(.always)
def pthread_join(thread: pthread_t) -> c_int:
    """`pthread_join(3)`, without what the thread returned."""
    return external_call["pthread_join", c_int](
        thread, Optional[ThreadArg](None)
    )


@inline(.always)
def pthread_join[
    T: AnyType, //
](thread: pthread_t, result: MutPointer[T, _]) -> c_int:
    return external_call["pthread_join", c_int](thread, Optional(result))


@inline(.always)
def pthread_detach(thread: pthread_t) -> c_int:
    return external_call["pthread_detach", c_int](thread)


@inline(.always)
def pthread_self() -> pthread_t:
    return external_call["pthread_self", pthread_t]()


@inline(.always)
def pthread_setaffinity_np[
    T: AnyType, //
](thread: pthread_t, size: c_size_t, cpus: ImmPointer[T, _]) -> c_int:
    """`pthread_setaffinity_np(3)`, Linux only."""
    comptime assert (
        CompilationTarget.is_linux()
    ), "pthread_setaffinity_np is only on Linux"
    return external_call["pthread_setaffinity_np", c_int](thread, size, cpus)


@inline(.always)
def pthread_getaffinity_np[
    T: AnyType, //
](thread: pthread_t, size: c_size_t, cpus: MutPointer[T, _]) -> c_int:
    """`pthread_getaffinity_np(3)`, Linux only."""
    comptime assert (
        CompilationTarget.is_linux()
    ), "pthread_getaffinity_np is only on Linux"
    return external_call["pthread_getaffinity_np", c_int](thread, size, cpus)


@inline(.always)
def pthread_attr_init[T: AnyType, //](attr: MutPointer[T, _]) -> c_int:
    return external_call["pthread_attr_init", c_int](attr)


@inline(.always)
def pthread_attr_destroy[T: AnyType, //](attr: MutPointer[T, _]) -> c_int:
    return external_call["pthread_attr_destroy", c_int](attr)


@inline(.always)
def pthread_attr_getstacksize[
    T: AnyType, S: AnyType, //
](attr: ImmPointer[T, _], size: MutPointer[S, _]) -> c_int:
    """`pthread_attr_getstacksize(3)`. `size` is a `size_t`."""
    return external_call["pthread_attr_getstacksize", c_int](attr, size)


@inline(.always)
def pthread_attr_setstacksize[
    T: AnyType, //
](attr: MutPointer[T, _], size: c_size_t) -> c_int:
    return external_call["pthread_attr_setstacksize", c_int](attr, size)


def pthread_mutex_init[T: AnyType, //](mutex: MutPointer[T, _]) -> c_int:
    """`pthread_mutex_init(3)` with default attributes. The standard library
    declares the attributes as a plain pointer, so NULL can't be passed: this
    makes a default set and passes that."""
    var attr = Array[UInt64, 8](fill=0)
    var rc = external_call["pthread_mutexattr_init", c_int](attr.unsafe_ptr())
    if rc != 0:
        return rc
    rc = pthread_mutex_init(mutex, attr.unsafe_ptr())
    _ = external_call["pthread_mutexattr_destroy", c_int](attr.unsafe_ptr())
    return rc


@inline(.always)
def pthread_mutex_init[
    T: AnyType, A: AnyType, //
](mutex: MutPointer[T, _], attr: ImmPointer[A, _]) -> c_int:
    return external_call["pthread_mutex_init", c_int](mutex, attr)


@inline(.always)
def pthread_mutex_destroy[T: AnyType, //](mutex: MutPointer[T, _]) -> c_int:
    return external_call["pthread_mutex_destroy", c_int](mutex)


@inline(.always)
def pthread_mutex_lock[T: AnyType, //](mutex: MutPointer[T, _]) -> c_int:
    return external_call["pthread_mutex_lock", c_int](mutex)


@inline(.always)
def pthread_mutex_trylock[T: AnyType, //](mutex: MutPointer[T, _]) -> c_int:
    return external_call["pthread_mutex_trylock", c_int](mutex)


@inline(.always)
def pthread_mutex_unlock[T: AnyType, //](mutex: MutPointer[T, _]) -> c_int:
    return external_call["pthread_mutex_unlock", c_int](mutex)


def pthread_cond_init[T: AnyType, //](cond: MutPointer[T, _]) -> c_int:
    """`pthread_cond_init(3)` with default attributes, made as in
    `pthread_mutex_init`."""
    var attr = Array[UInt64, 8](fill=0)
    var rc = external_call["pthread_condattr_init", c_int](attr.unsafe_ptr())
    if rc != 0:
        return rc
    rc = pthread_cond_init(cond, attr.unsafe_ptr())
    _ = external_call["pthread_condattr_destroy", c_int](attr.unsafe_ptr())
    return rc


@inline(.always)
def pthread_cond_init[
    T: AnyType, A: AnyType, //
](cond: MutPointer[T, _], attr: ImmPointer[A, _]) -> c_int:
    return external_call["pthread_cond_init", c_int](cond, attr)


@inline(.always)
def pthread_cond_destroy[T: AnyType, //](cond: MutPointer[T, _]) -> c_int:
    return external_call["pthread_cond_destroy", c_int](cond)


@inline(.always)
def pthread_cond_wait[
    T: AnyType, M: AnyType, //
](cond: MutPointer[T, _], mutex: MutPointer[M, _]) -> c_int:
    return external_call["pthread_cond_wait", c_int](cond, mutex)


@inline(.always)
def pthread_cond_timedwait[
    T: AnyType, M: AnyType, A: AnyType, //
](
    cond: MutPointer[T, _], mutex: MutPointer[M, _], abstime: ImmPointer[A, _]
) -> c_int:
    """`pthread_cond_timedwait(3)`. `abstime` is a `struct timespec`."""
    return external_call["pthread_cond_timedwait", c_int](cond, mutex, abstime)


@inline(.always)
def pthread_cond_signal[T: AnyType, //](cond: MutPointer[T, _]) -> c_int:
    return external_call["pthread_cond_signal", c_int](cond)


@inline(.always)
def pthread_cond_broadcast[T: AnyType, //](cond: MutPointer[T, _]) -> c_int:
    return external_call["pthread_cond_broadcast", c_int](cond)


@inline(.always)
def pthread_kill(thread: pthread_t, sig: c_int) -> c_int:
    return external_call["pthread_kill", c_int](thread, sig)


@inline(.always)
def pthread_sigmask[T: AnyType, //](how: c_int, set: ImmPointer[T, _]) -> c_int:
    """`pthread_sigmask(3)`: `sigprocmask` for this thread. Returns the error,
    and doesn't set `errno`."""
    return external_call["pthread_sigmask", c_int](
        how,
        Optional(set),
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def pthread_sigmask[
    T: AnyType, O: AnyType, //
](how: c_int, set: ImmPointer[T, _], old: MutPointer[O, _]) -> c_int:
    return external_call["pthread_sigmask", c_int](
        how, Optional(set), Optional(old)
    )


@inline(.always)
def pthread_key_create(key: MutPointer[pthread_key_t, _]) -> c_int:
    """`pthread_key_create(3)`, without a destructor."""
    return external_call["pthread_key_create", c_int](
        key, Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None)
    )


@inline(.always)
def pthread_key_create(
    key: MutPointer[pthread_key_t, _], destructor: KeyDestructor
) -> c_int:
    """`pthread_key_create(3)`. `destructor` gets a thread's value when the
    thread ends, if that isn't NULL."""
    # The same declaration as without one: a function that can be NULL.
    var f = destructor
    return external_call["pthread_key_create", c_int](
        key,
        Pointer(to=f).unsafe_bitcast[
            Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]
        ]()[],
    )


@inline(.always)
def pthread_key_delete(key: pthread_key_t) -> c_int:
    return external_call["pthread_key_delete", c_int](key)


@inline(.always)
def pthread_getspecific(key: pthread_key_t) -> Optional[ThreadArg]:
    """`pthread_getspecific(3)`. `None` if this thread hasn't set one."""
    return external_call["pthread_getspecific", Optional[ThreadArg]](key)


@inline(.always)
def pthread_setspecific(
    key: pthread_key_t, value: Optional[ThreadArg]
) -> c_int:
    return external_call["pthread_setspecific", c_int](key, value)


@inline(.always)
def pthread_set_qos_class_self_np(qos: c_uint, priority: c_int) -> c_int:
    comptime assert (
        CompilationTarget.is_macos()
    ), "pthread_set_qos_class_self_np is only on macOS"
    return external_call["pthread_set_qos_class_self_np", c_int](qos, priority)


# From sched.h. It was released here, so it stays: see tests/layout.sh.
@inline(.always)
def sched_yield() -> c_int:
    return external_call["sched_yield", c_int]()
