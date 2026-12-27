"""Readiness: sys/epoll.h (Linux) and sys/event.h (macOS)."""

from std.ffi import c_int, external_call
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
