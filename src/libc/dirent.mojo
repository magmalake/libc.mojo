"""Reading directories: dirent.h."""

from std.ffi import CStringSpan, c_int, external_call

comptime DirPtr = MutPointer[NoneType, MutUnsafeUntrackedOrigin]
"""C's `DIR *`."""


@inline(.always)
def opendir(path: CStringSpan[_]) -> Optional[DirPtr]:
    return external_call["opendir", Optional[DirPtr]](path)


@inline(.always)
def readdir(dir: DirPtr) -> Optional[DirPtr]:
    """`readdir(3)`: the next `struct dirent`, or `None` at the end. It is valid
    until the next call. The name, a C string, is at byte 19 on Linux and 21 on
    macOS."""
    return external_call["readdir", Optional[DirPtr]](dir)


@inline(.always)
def closedir(dir: DirPtr) -> c_int:
    return external_call["closedir", c_int](dir)
