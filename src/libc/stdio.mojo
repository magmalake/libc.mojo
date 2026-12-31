"""Streams: stdio.h."""

from std.ffi import CStringSpan, c_int, c_long, c_size_t, external_call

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


@inline(.always)
def fread[
    T: AnyType, //
](
    buf: MutPointer[T, _], size: c_size_t, count: c_size_t, stream: FilePtr
) -> c_size_t:
    return external_call["fread", c_size_t](buf, size, count, stream)


@inline(.always)
def fgetc(stream: FilePtr) -> c_int:
    """`fgetc(3)`. Returns -1, `EOF`, at the end."""
    return external_call["fgetc", c_int](stream)


@inline(.always)
def getchar() -> c_int:
    """`getchar(3)`: `fgetc` on standard input."""
    return external_call["getchar", c_int]()


@inline(.always)
def feof(stream: FilePtr) -> c_int:
    return external_call["feof", c_int](stream)


@inline(.always)
def fseek(stream: FilePtr, offset: c_long, whence: c_int) -> c_int:
    return external_call["fseek", c_int](stream, offset, whence)


@inline(.always)
def ftell(stream: FilePtr) -> c_long:
    return external_call["ftell", c_long](stream)
