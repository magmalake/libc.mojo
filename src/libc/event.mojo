"""Readiness: sys/epoll.h, sys/eventfd.h, sys/timerfd.h and
sys/signalfd.h (Linux), and sys/event.h (macOS)."""

from std.ffi import c_int, c_uint, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def epoll_create1(flags: c_int) -> c_int:
    comptime assert CompilationTarget.is_linux(), "epoll is only on Linux"
    return external_call["epoll_create1", c_int](flags)


@inline(.always)
def epoll_ctl[
    T: AnyType, //
](epfd: c_int, op: c_int, fd: c_int, event: ImmPointer[T, _]) -> c_int:
    comptime assert CompilationTarget.is_linux(), "epoll is only on Linux"
    return external_call["epoll_ctl", c_int](epfd, op, fd, Optional(event))


@inline(.always)
def epoll_wait[
    T: AnyType, //
](
    epfd: c_int, events: MutPointer[T, _], maxevents: c_int, timeout_ms: c_int
) -> c_int:
    comptime assert CompilationTarget.is_linux(), "epoll is only on Linux"
    return external_call["epoll_wait", c_int](
        epfd, events, maxevents, timeout_ms
    )


@inline(.always)
def eventfd(initval: c_uint, flags: c_int) -> c_int:
    comptime assert CompilationTarget.is_linux(), "eventfd is only on Linux"
    return external_call["eventfd", c_int](initval, flags)


@inline(.always)
def timerfd_create(clock: c_int, flags: c_int) -> c_int:
    comptime assert CompilationTarget.is_linux(), "timerfd is only on Linux"
    return external_call["timerfd_create", c_int](clock, flags)


@inline(.always)
def timerfd_settime[
    T: AnyType, //
](fd: c_int, flags: c_int, new: ImmPointer[T, _]) -> c_int:
    """`timerfd_settime(2)`, without the previous setting. `new` is a `struct
    itimerspec`: the interval, then the first expiry, each two 64-bit integers
    for seconds and nanoseconds."""
    comptime assert CompilationTarget.is_linux(), "timerfd is only on Linux"
    return external_call["timerfd_settime", c_int](
        fd,
        flags,
        new,
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def timerfd_settime[
    T: AnyType, O: AnyType, //
](
    fd: c_int, flags: c_int, new: ImmPointer[T, _], old: MutPointer[O, _]
) -> c_int:
    comptime assert CompilationTarget.is_linux(), "timerfd is only on Linux"
    return external_call["timerfd_settime", c_int](
        fd, flags, new, Optional(old)
    )


@inline(.always)
def kqueue() -> c_int:
    comptime assert CompilationTarget.is_macos(), "kqueue is only on macOS"
    return external_call["kqueue", c_int]()


@inline(.always)
def kevent[
    C: AnyType,
    E: AnyType,
    T: AnyType,
    co: ImmOrigin,
    eo: MutOrigin,
    to: ImmOrigin,
    //,
](
    kq: c_int,
    changes: Optional[ImmPointer[C, co]],
    nchanges: c_int,
    events: Optional[MutPointer[E, eo]],
    nevents: c_int,
    timeout: Optional[ImmPointer[T, to]],
) -> c_int:
    """`kevent(2)`. `timeout` is a `struct timespec`; `None` waits forever."""
    comptime assert CompilationTarget.is_macos(), "kqueue is only on macOS"
    return external_call["kevent", c_int](
        kq, changes, nchanges, events, nevents, timeout
    )


@inline(.always)
def kevent64[
    C: AnyType,
    E: AnyType,
    T: AnyType,
    co: ImmOrigin,
    eo: MutOrigin,
    to: ImmOrigin,
    //,
](
    kq: c_int,
    changes: Optional[ImmPointer[C, co]],
    nchanges: c_int,
    events: Optional[MutPointer[E, eo]],
    nevents: c_int,
    flags: c_uint,
    timeout: Optional[ImmPointer[T, to]],
) -> c_int:
    """`kevent64(2)`, macOS only: `kevent` with 48-byte events, `struct
    kevent64_s`."""
    comptime assert CompilationTarget.is_macos(), "kevent64 is only on macOS"
    return external_call["kevent64", c_int](
        kq, changes, nchanges, events, nevents, flags, timeout
    )


@inline(.always)
def eventfd_write(fd: c_int, value: UInt64) -> c_int:
    comptime assert (
        CompilationTarget.is_linux()
    ), "eventfd_write is only on Linux"
    return external_call["eventfd_write", c_int](fd, value)


@inline(.always)
def signalfd[
    T: AnyType, //
](fd: c_int, mask: ImmPointer[T, _], flags: c_int) -> c_int:
    """`signalfd(2)`, Linux only. An `fd` of -1 makes a new one. `mask` is a
    `sigset_t`, 128 bytes."""
    comptime assert CompilationTarget.is_linux(), "signalfd is only on Linux"
    return external_call["signalfd", c_int](fd, mask, flags)
