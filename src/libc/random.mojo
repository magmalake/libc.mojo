"""Random bytes: sys/random.h and stdlib.h."""

from std.ffi import c_int, c_size_t, c_ssize_t, c_uint, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def getentropy[
    T: AnyType, //
](buf: MutPointer[T, _], length: c_size_t) -> c_int:
    """`getentropy(3)`, on Linux and macOS. At most 256 bytes a call."""
    return external_call["getentropy", c_int](buf, length)


@inline(.always)
def getrandom[
    T: AnyType, //
](buf: MutPointer[T, _], length: c_size_t, flags: c_uint) -> c_ssize_t:
    """`getrandom(2)`, Linux only. Can fill less than `length`."""
    comptime assert CompilationTarget.is_linux(), "getrandom is only on Linux"
    return external_call["getrandom", c_ssize_t](buf, length, flags)


@inline(.always)
def arc4random_buf[T: AnyType, //](buf: MutPointer[T, _], length: c_size_t):
    """`arc4random_buf(3)`, macOS only here: on Linux it needs glibc 2.36."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "arc4random_buf is only on macOS"
    external_call["arc4random_buf", NoneType](buf, length)
