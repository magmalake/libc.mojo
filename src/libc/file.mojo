"""Files and descriptors: unistd.h, fcntl.h, sys/ioctl.h, sys/statvfs.h."""

from std.ffi import (
    CStringSpan,
    c_int,
    c_size_t,
    c_ssize_t,
    c_ulong,
    external_call,
)

from .types import off_t


@inline(.always)
def open[
    *Ts: TrivialRegisterPassable
](path: CStringSpan[_], flags: c_int, *mode: *Ts) -> c_int:
    """`open(2)`. Pass a `c_int` mode with `O_CREAT`."""
    return external_call["open", c_int, num_fixed_args=2](path, flags, *mode)


@inline(.always)
def read[
    T: AnyType, //
](fd: c_int, buf: MutPointer[T, _], count: c_size_t) -> c_ssize_t:
    return external_call["read", c_ssize_t](fd, buf, count)


@inline(.always)
def write[
    T: AnyType, //
](fd: c_int, buf: ImmPointer[T, _], count: c_size_t) -> c_ssize_t:
    return external_call["write", c_ssize_t](fd, buf, count)


@inline(.always)
def close(fd: c_int) -> c_int:
    return external_call["close", c_int](fd)


@inline(.always)
def dup(fd: c_int) -> c_int:
    return external_call["dup", c_int](fd)


@inline(.always)
def dup2(fd: c_int, to: c_int) -> c_int:
    return external_call["dup2", c_int](fd, to)


@inline(.always)
def pipe[T: AnyType, //](fds: MutPointer[T, _]) -> c_int:
    """`pipe(2)`. `fds` has room for two `c_int`s: read end, write end."""
    return external_call["pipe", c_int](fds)


@inline(.always)
def fcntl[
    *Ts: TrivialRegisterPassable
](fd: c_int, cmd: c_int, *args: *Ts) -> c_int:
    """`fcntl(2)`. Variadic after `cmd`: a `c_int`, or a pointer for locks."""
    return external_call["fcntl", c_int, num_fixed_args=2](fd, cmd, *args)


@inline(.always)
def ioctl[
    *Ts: TrivialRegisterPassable
](fd: c_int, request: c_ulong, *args: *Ts) -> c_int:
    """`ioctl(2)`. Variadic after `request`."""
    return external_call["ioctl", c_int, num_fixed_args=2](fd, request, *args)


@inline(.always)
def ftruncate(fd: c_int, length: off_t) -> c_int:
    return external_call["ftruncate", c_int](fd, length)


@inline(.always)
def isatty(fd: c_int) -> c_int:
    return external_call["isatty", c_int](fd)


@inline(.always)
def rename(old: CStringSpan[_], new: CStringSpan[_]) -> c_int:
    return external_call["rename", c_int](old, new)


@inline(.always)
def unlink(path: CStringSpan[_]) -> c_int:
    return external_call["unlink", c_int](path)


@inline(.always)
def statvfs[
    T: AnyType, //
](path: CStringSpan[_], buf: MutPointer[T, _]) -> c_int:
    """`statvfs(3)`. `buf` is a `struct statvfs`: 112 bytes on Linux x86-64
    and arm64, 64 on macOS."""
    return external_call["statvfs", c_int](path, buf)


@inline(.always)
def utimes[
    T: AnyType, o: ImmOrigin, //
](path: CStringSpan[_], times: Optional[ImmPointer[T, o]]) -> c_int:
    """`utimes(2)`. `times` is two `struct timeval`s; `None` means now."""
    return external_call["utimes", c_int](path, times)


@inline(.always)
def utimes(path: CStringSpan[_]) -> c_int:
    """`utimes(2)` with no times: sets both to now."""
    return external_call["utimes", c_int](
        path, Optional[ImmPointer[NoneType, ImmUnsafeUntrackedOrigin]](None)
    )
