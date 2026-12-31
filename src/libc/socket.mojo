"""Sockets: sys/socket.h, sys/uio.h and poll.h. Addresses are pointers to any type, so a
byte buffer works as a `struct sockaddr`."""

from std.ffi import c_int, c_size_t, c_ssize_t, c_uint, external_call
from std.sys.info import CompilationTarget

from .types import nfds_t, off_t, socklen_t

comptime _NoAddr = Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]


@inline(.always)
def socket(domain: c_int, type: c_int, protocol: c_int) -> c_int:
    return external_call["socket", c_int](domain, type, protocol)


@inline(.always)
def socketpair[
    T: AnyType, //
](domain: c_int, type: c_int, protocol: c_int, fds: MutPointer[T, _]) -> c_int:
    """`socketpair(2)`. `fds` has room for two `c_int`s."""
    return external_call["socketpair", c_int](domain, type, protocol, fds)


@inline(.always)
def bind[
    T: AnyType, //
](fd: c_int, addr: ImmPointer[T, _], addrlen: socklen_t) -> c_int:
    return external_call["bind", c_int](fd, addr, addrlen)


@inline(.always)
def listen(fd: c_int, backlog: c_int) -> c_int:
    return external_call["listen", c_int](fd, backlog)


@inline(.always)
def connect[
    T: AnyType, //
](fd: c_int, addr: ImmPointer[T, _], addrlen: socklen_t) -> c_int:
    return external_call["connect", c_int](fd, addr, addrlen)


@inline(.always)
def accept(fd: c_int) -> c_int:
    """`accept(2)` without the peer's address."""
    return external_call["accept", c_int](fd, _NoAddr(None), _NoAddr(None))


@inline(.always)
def accept[
    T: AnyType, L: AnyType, //
](fd: c_int, addr: MutPointer[T, _], addrlen: MutPointer[L, _]) -> c_int:
    """`accept(2)`. `addrlen` is a `socklen_t`: the room in `addr`, then the
    size written."""
    return external_call["accept", c_int](fd, Optional(addr), Optional(addrlen))


@inline(.always)
def accept4(fd: c_int, flags: c_int) -> c_int:
    """`accept4(2)`, Linux only, without the peer's address."""
    comptime assert CompilationTarget.is_linux(), "accept4 is only on Linux"
    return external_call["accept4", c_int](
        fd, _NoAddr(None), _NoAddr(None), flags
    )


@inline(.always)
def accept4[
    T: AnyType, L: AnyType, //
](
    fd: c_int,
    addr: MutPointer[T, _],
    addrlen: MutPointer[L, _],
    flags: c_int,
) -> c_int:
    """`accept4(2)`, Linux only."""
    comptime assert CompilationTarget.is_linux(), "accept4 is only on Linux"
    return external_call["accept4", c_int](
        fd, Optional(addr), Optional(addrlen), flags
    )


@inline(.always)
def send[
    T: AnyType, //
](fd: c_int, buf: ImmPointer[T, _], len: c_size_t, flags: c_int) -> c_ssize_t:
    return external_call["send", c_ssize_t](fd, buf, len, flags)


@inline(.always)
def recv[
    T: AnyType, //
](fd: c_int, buf: MutPointer[T, _], len: c_size_t, flags: c_int) -> c_ssize_t:
    return external_call["recv", c_ssize_t](fd, buf, len, flags)


@inline(.always)
def sendto[
    T: AnyType, A: AnyType, //
](
    fd: c_int,
    buf: ImmPointer[T, _],
    len: c_size_t,
    flags: c_int,
    addr: ImmPointer[A, _],
    addrlen: socklen_t,
) -> c_ssize_t:
    return external_call["sendto", c_ssize_t](
        fd, buf, len, flags, addr, addrlen
    )


@inline(.always)
def recvfrom[
    T: AnyType, A: AnyType, L: AnyType, //
](
    fd: c_int,
    buf: MutPointer[T, _],
    len: c_size_t,
    flags: c_int,
    addr: MutPointer[A, _],
    addrlen: MutPointer[L, _],
) -> c_ssize_t:
    return external_call["recvfrom", c_ssize_t](
        fd, buf, len, flags, Optional(addr), Optional(addrlen)
    )


@inline(.always)
def writev[
    T: AnyType, //
](fd: c_int, iov: ImmPointer[T, _], iovcnt: c_int) -> c_ssize_t:
    """`writev(2)`. Each entry of `iov` is an address and a length, both 64
    bits."""
    return external_call["writev", c_ssize_t](fd, iov, iovcnt)


@inline(.always)
def sendmsg[
    T: AnyType, //
](fd: c_int, msg: ImmPointer[T, _], flags: c_int) -> c_ssize_t:
    """`sendmsg(2)`. `msg` is a `struct msghdr`, whose layout differs between
    Linux and macOS."""
    return external_call["sendmsg", c_ssize_t](fd, msg, flags)


@inline(.always)
def sendmmsg[
    T: AnyType, //
](fd: c_int, msgs: MutPointer[T, _], count: c_uint, flags: c_int) -> c_int:
    """`sendmmsg(2)`, Linux only. `msgs` is `count` `struct mmsghdr`s, and
    receives how much of each was sent."""
    comptime assert CompilationTarget.is_linux(), "sendmmsg is only on Linux"
    return external_call["sendmmsg", c_int](fd, msgs, count, flags)


@inline(.always)
def recvmmsg[
    T: AnyType, //
](fd: c_int, msgs: MutPointer[T, _], count: c_uint, flags: c_int) -> c_int:
    """`recvmmsg(2)` without a timeout, Linux only."""
    comptime assert CompilationTarget.is_linux(), "recvmmsg is only on Linux"
    return external_call["recvmmsg", c_int](
        fd, msgs, count, flags, _NoAddr(None)
    )


@inline(.always)
def recvmmsg[
    T: AnyType, S: AnyType, //
](
    fd: c_int,
    msgs: MutPointer[T, _],
    count: c_uint,
    flags: c_int,
    timeout: MutPointer[S, _],
) -> c_int:
    """`recvmmsg(2)`, Linux only. `timeout` is a `struct timespec`, and
    receives the time left."""
    comptime assert CompilationTarget.is_linux(), "recvmmsg is only on Linux"
    return external_call["recvmmsg", c_int](
        fd, msgs, count, flags, Optional(timeout)
    )


@inline(.always)
def shutdown(fd: c_int, how: c_int) -> c_int:
    return external_call["shutdown", c_int](fd, how)


@inline(.always)
def getsockname[
    T: AnyType, L: AnyType, //
](fd: c_int, addr: MutPointer[T, _], addrlen: MutPointer[L, _]) -> c_int:
    return external_call["getsockname", c_int](fd, addr, addrlen)


@inline(.always)
def getpeername[
    T: AnyType, L: AnyType, //
](fd: c_int, addr: MutPointer[T, _], addrlen: MutPointer[L, _]) -> c_int:
    return external_call["getpeername", c_int](fd, addr, addrlen)


@inline(.always)
def setsockopt[
    T: AnyType, //
](
    fd: c_int,
    level: c_int,
    name: c_int,
    value: ImmPointer[T, _],
    len: socklen_t,
) -> c_int:
    return external_call["setsockopt", c_int](fd, level, name, value, len)


@inline(.always)
def getsockopt[
    T: AnyType, L: AnyType, //
](
    fd: c_int,
    level: c_int,
    name: c_int,
    value: MutPointer[T, _],
    len: MutPointer[L, _],
) -> c_int:
    return external_call["getsockopt", c_int](fd, level, name, value, len)


@inline(.always)
def poll[
    T: AnyType, //
](fds: MutPointer[T, _], nfds: nfds_t, timeout_ms: c_int) -> c_int:
    """`poll(2)`. Each entry of `fds` is 8 bytes: a `c_int` descriptor, then
    two `c_short`s, the events wanted and the events seen."""
    return external_call["poll", c_int](fds, nfds, timeout_ms)


@inline(.always)
def readv[
    T: AnyType, //
](fd: c_int, iov: ImmPointer[T, _], iovcnt: c_int) -> c_ssize_t:
    """`readv(2)`. `iov` is as for `writev`."""
    return external_call["readv", c_ssize_t](fd, iov, iovcnt)


@inline(.always)
def recvmsg[
    T: AnyType, //
](fd: c_int, msg: MutPointer[T, _], flags: c_int) -> c_ssize_t:
    """`recvmsg(2)`. `msg` is a `struct msghdr`, as for `sendmsg`, and receives the
    address's length and the flags."""
    return external_call["recvmsg", c_ssize_t](fd, msg, flags)


@inline(.always)
def sendfile(socket: c_int, file: c_int, count: c_size_t) -> c_ssize_t:
    """`sendfile(2)` as Linux has it, from the file's position."""
    comptime assert CompilationTarget.is_linux(), "sendfile is only on Linux"
    return external_call["sendfile", c_ssize_t](
        socket, file, _NoAddr(None), count
    )


@inline(.always)
def sendfile[
    T: AnyType, //
](
    socket: c_int, file: c_int, offset: MutPointer[T, _], count: c_size_t
) -> c_ssize_t:
    """`sendfile(2)` as Linux has it. `offset` is an `off_t`, and receives where
    it stopped."""
    comptime assert CompilationTarget.is_linux(), "sendfile is only on Linux"
    return external_call["sendfile", c_ssize_t](
        socket, file, Optional(offset), count
    )


@inline(.always)
def sendfile[
    T: AnyType, //
](
    file: c_int,
    socket: c_int,
    offset: off_t,
    length: MutPointer[T, _],
    flags: c_int,
) -> c_int:
    """`sendfile(2)` as macOS has it: the file comes first. `length` is an
    `off_t`, 0 for all of the file, and receives how much was sent."""
    comptime assert CompilationTarget.is_macos(), "sendfile is only on macOS"
    return external_call["sendfile", c_int](
        file, socket, offset, length, _NoAddr(None), flags
    )
