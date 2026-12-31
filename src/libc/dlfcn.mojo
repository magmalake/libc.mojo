"""Loaded libraries: dlfcn.h."""

from std.ffi import CStringSpan, c_int, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def dlsym[
    o: MutOrigin, //
](handle: Optional[MutPointer[NoneType, o]], name: CStringSpan[_]) -> Optional[
    Pointer[NoneType, MutUnsafeUntrackedOrigin]
]:
    """`dlsym(3)`. `None` is NULL."""
    return external_call[
        "dlsym", Optional[Pointer[NoneType, MutUnsafeUntrackedOrigin]]
    ](handle, name)


@inline(.always)
def dlsym(
    name: CStringSpan[_],
) -> Optional[Pointer[NoneType, MutUnsafeUntrackedOrigin]]:
    """`dlsym(3)` in the default scope, `RTLD_DEFAULT`: the program and the
    libraries it loaded."""
    # NULL on Linux and -2 on macOS, which a pointer can't be made from.
    var handle = 0 if CompilationTarget.is_linux() else -2
    return dlsym(
        Pointer(to=handle).unsafe_bitcast[
            Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]
        ]()[],
        name,
    )


@inline(.always)
def dladdr[
    T: AnyType, I: AnyType, //
](address: ImmPointer[T, _], info: MutPointer[I, _]) -> c_int:
    """`dladdr(3)`: which library holds `address`. Returns 0 if none does.
    `info` is a `Dl_info`, four addresses: the file's name, where it is loaded,
    the nearest symbol's name, and that symbol."""
    return external_call["dladdr", c_int](address, info)
