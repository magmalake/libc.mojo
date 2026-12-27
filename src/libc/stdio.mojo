"""Streams: stdio.h."""

from std.ffi import CStringSpan, c_int, c_size_t, external_call

comptime FilePtr = Optional[Pointer[NoneType, MutUnsafeUntrackedOrigin]]
"""C's `FILE *`. `None` is NULL."""


@inline(.always)
def fopen(path: CStringSpan[_], mode: CStringSpan[_]) -> FilePtr:
    return external_call["fopen", FilePtr](path, mode)


@inline(.always)
def fclose(stream: FilePtr) -> c_int:
    return external_call["fclose", c_int](stream)


@inline(.always)
def fflush(stream: FilePtr) -> c_int:
    """`fflush(3)`. `None` flushes every open output stream."""
    return external_call["fflush", c_int](stream)


@inline(.always)
def fileno(stream: FilePtr) -> c_int:
    return external_call["fileno", c_int](stream)


@inline(.always)
def fwrite[
    T: AnyType, //
](
    buf: ImmPointer[T, _], size: c_size_t, count: c_size_t, stream: FilePtr
) -> c_size_t:
    return external_call["fwrite", c_size_t](buf, size, count, stream)
