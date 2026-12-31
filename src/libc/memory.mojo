"""Memory mappings: sys/mman.h."""

from std.ffi import c_int, c_size_t, external_call

from .types import off_t


@inline(.always)
def mmap(
    length: c_size_t, prot: c_int, flags: c_int, fd: c_int, offset: off_t
) -> MutPointer[NoneType, MutUnsafeUntrackedOrigin]:
    """`mmap(2)` at an address the kernel picks. It failed if the address
    is -1 (`MAP_FAILED`)."""
    return external_call[
        "mmap", MutPointer[NoneType, MutUnsafeUntrackedOrigin]
    ](
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
        length,
        prot,
        flags,
        fd,
        offset,
    )


@inline(.always)
def mmap[
    T: AnyType, //
](
    addr: MutPointer[T, _],
    length: c_size_t,
    prot: c_int,
    flags: c_int,
    fd: c_int,
    offset: off_t,
) -> MutPointer[NoneType, MutUnsafeUntrackedOrigin]:
    """`mmap(2)` at or near `addr`."""
    return external_call[
        "mmap", MutPointer[NoneType, MutUnsafeUntrackedOrigin]
    ](Optional(addr), length, prot, flags, fd, offset)


@inline(.always)
def munmap[T: AnyType, //](addr: MutPointer[T, _], length: c_size_t) -> c_int:
    return external_call["munmap", c_int](addr, length)


@inline(.always)
def msync[
    T: AnyType, //
](addr: MutPointer[T, _], length: c_size_t, flags: c_int) -> c_int:
    return external_call["msync", c_int](addr, length, flags)


@inline(.always)
def getpagesize() -> c_int:
    return external_call["getpagesize", c_int]()


@inline(.always)
def madvise[
    T: AnyType, //
](addr: MutPointer[T, _], length: c_size_t, advice: c_int) -> c_int:
    return external_call["madvise", c_int](addr, length, advice)


@inline(.always)
def mprotect[
    T: AnyType, //
](addr: MutPointer[T, _], length: c_size_t, prot: c_int) -> c_int:
    return external_call["mprotect", c_int](addr, length, prot)
