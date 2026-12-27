"""Names and addresses: netdb.h, arpa/inet.h and ifaddrs.h."""

from std.ffi import CStringSpan, c_char, c_int, external_call

from .types import socklen_t


@inline(.always)
def getaddrinfo[
    H: AnyType, R: AnyType, //
](
    node: CStringSpan[_], hints: ImmPointer[H, _], res: MutPointer[R, _]
) -> c_int:
    """`getaddrinfo(3)` with no service. `res` receives the list's address;
    pass it to `freeaddrinfo`."""
    return external_call["getaddrinfo", c_int](
        node,
        Optional[ImmPointer[c_char, ImmUnsafeUntrackedOrigin]](None),
        hints,
        res,
    )


@inline(.always)
def getaddrinfo[
    H: AnyType, R: AnyType, //
](
    node: CStringSpan[_],
    service: ImmPointer[c_char, _],
    hints: ImmPointer[H, _],
    res: MutPointer[R, _],
) -> c_int:
    """`getaddrinfo(3)` with a service name or port number."""
    return external_call["getaddrinfo", c_int](
        node, Optional(service), hints, res
    )


@inline(.always)
def freeaddrinfo[T: AnyType, //](res: MutPointer[T, _]):
    external_call["freeaddrinfo", NoneType](res)


@inline(.always)
def gai_strerror(code: c_int) -> ImmPointer[c_char, ImmUnsafeUntrackedOrigin]:
    return external_call[
        "gai_strerror", ImmPointer[c_char, ImmUnsafeUntrackedOrigin]
    ](code)


@inline(.always)
def inet_pton[
    T: AnyType, //
](family: c_int, src: CStringSpan[_], dst: MutPointer[T, _]) -> c_int:
    return external_call["inet_pton", c_int](family, src, dst)


@inline(.always)
def inet_ntop[
    T: AnyType, D: AnyType, //
](
    family: c_int, src: ImmPointer[T, _], dst: MutPointer[D, _], size: socklen_t
) -> Bool:
    """`inet_ntop(3)`: writes the text to `dst`. False on failure, where C
    returns NULL."""
    var r = external_call[
        "inet_ntop", ImmPointer[c_char, ImmUnsafeUntrackedOrigin]
    ](family, src, dst, size)
    return Int(r) != 0


@inline(.always)
def getifaddrs[T: AnyType, //](list: MutPointer[T, _]) -> c_int:
    """`getifaddrs(3)`. `list` receives the list's address; pass it to
    `freeifaddrs`."""
    return external_call["getifaddrs", c_int](list)


@inline(.always)
def freeifaddrs[T: AnyType, //](list: MutPointer[T, _]):
    external_call["freeifaddrs", NoneType](list)
