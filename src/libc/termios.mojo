"""Terminal settings: termios.h."""

from std.ffi import c_int, external_call


@inline(.always)
def tcgetattr[T: AnyType, //](fd: c_int, termios: MutPointer[T, _]) -> c_int:
    """`tcgetattr(3)`. `termios` is a `struct termios`: 60 bytes on Linux, 72
    on macOS."""
    return external_call["tcgetattr", c_int](fd, termios)


@inline(.always)
def tcsetattr[
    T: AnyType, //
](fd: c_int, actions: c_int, termios: ImmPointer[T, _]) -> c_int:
    """`tcsetattr(3)`. `actions` says when: 0, `TCSANOW`, is at once."""
    return external_call["tcsetattr", c_int](fd, actions, termios)
