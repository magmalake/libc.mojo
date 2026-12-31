"""Bytes and C strings: string.h.

The bytes functions take lengths in bytes, not elements.
"""

from std.ffi import CStringSpan, c_char, c_int, c_size_t, external_call


@inline(.always)
def strerror(code: c_int) -> ImmPointer[c_char, ImmUnsafeUntrackedOrigin]:
    return external_call[
        "strerror", ImmPointer[c_char, ImmUnsafeUntrackedOrigin]
    ](code)


@inline(.always)
def strlen(text: CStringSpan[_]) -> c_size_t:
    return external_call["strlen", c_size_t](text)


@inline(.always)
def memcpy[
    T: AnyType, S: AnyType, //
](dest: MutPointer[T, _], src: ImmPointer[S, _], count: c_size_t) -> MutPointer[
    NoneType, MutUnsafeUntrackedOrigin
]:
    """`memcpy(3)`. Returns `dest`. The two can't overlap."""
    return external_call[
        "memcpy", MutPointer[NoneType, MutUnsafeUntrackedOrigin]
    ](dest, src, count)


@inline(.always)
def memmove[
    T: AnyType, S: AnyType, //
](dest: MutPointer[T, _], src: ImmPointer[S, _], count: c_size_t) -> MutPointer[
    NoneType, MutUnsafeUntrackedOrigin
]:
    """`memmove(3)`: `memcpy` for memory that overlaps.

    Mojo refuses two pointers into one value here. To pass them, cast `src` with
    `unsafe_origin_cast[MutUnsafeUntrackedOrigin]()`, and keep the value alive.
    """
    return external_call[
        "memmove", MutPointer[NoneType, MutUnsafeUntrackedOrigin]
    ](dest, src, count)


@inline(.always)
def memset[
    T: AnyType, //
](dest: MutPointer[T, _], value: c_int, count: c_size_t) -> MutPointer[
    NoneType, MutUnsafeUntrackedOrigin
]:
    return external_call[
        "memset", MutPointer[NoneType, MutUnsafeUntrackedOrigin]
    ](dest, value, count)


@inline(.always)
def memcmp[
    T: AnyType, S: AnyType, //
](a: ImmPointer[T, _], b: ImmPointer[S, _], count: c_size_t) -> c_int:
    return external_call["memcmp", c_int](a, b, count)
