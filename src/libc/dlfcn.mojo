"""Loaded libraries: dlfcn.h."""

from std.ffi import c_int, external_call

# Defined where it was first released: see tests/layout.sh.
from .process import dlsym  # noqa: unused-import


@inline(.always)
def dladdr[
    T: AnyType, I: AnyType, //
](address: ImmPointer[T, _], info: MutPointer[I, _]) -> c_int:
    """`dladdr(3)`: which library holds `address`. Returns 0 if none does.
    `info` is a `Dl_info`, four addresses: the file's name, where it is loaded,
    the nearest symbol's name, and that symbol."""
    return external_call["dladdr", c_int](address, info)
