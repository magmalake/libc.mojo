"""Memory, the environment, numbers and leaving: stdlib.h."""

from std.ffi import CStringSpan, c_char, c_int, c_size_t, external_call


@inline(.always)
def getenv(
    name: CStringSpan[_],
) -> Optional[ImmPointer[c_char, ImmUnsafeUntrackedOrigin]]:
    """`getenv(3)`. `None` if the variable isn't set. The value belongs to the
    environment: `setenv` can change or free it."""
    return external_call[
        "getenv", Optional[ImmPointer[c_char, ImmUnsafeUntrackedOrigin]]
    ](name)


@inline(.always)
def setenv(
    name: CStringSpan[_], value: CStringSpan[_], overwrite: c_int
) -> c_int:
    return external_call["setenv", c_int](name, value, overwrite)


@inline(.always)
def system(command: CStringSpan[_]) -> c_int:
    return external_call["system", c_int](command)


@inline(.always)
def strtod(text: CStringSpan[_]) -> Float64:
    """`strtod(3)`, without where the number ended."""
    return external_call["strtod", Float64](
        text, Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None)
    )


@inline(.always)
def strtod[
    E: AnyType, //
](text: CStringSpan[_], end: MutPointer[E, _]) -> Float64:
    """`strtod(3)`. `end` receives the address after the number."""
    return external_call["strtod", Float64](text, Optional(end))


@inline(.always)
def malloc(
    size: c_size_t,
) -> Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]:
    """`malloc(3)`. `None` if there is no memory. Mojo's own `alloc` is a different
    allocator: give this back with `libc.free`."""
    return external_call[
        "malloc", Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]
    ](size)


@inline(.always)
def calloc(
    count: c_size_t, size: c_size_t
) -> Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]:
    """`calloc(3)`: zeroed memory, or `None`."""
    return external_call[
        "calloc", Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]
    ](count, size)


@inline(.always)
def aligned_alloc(
    alignment: c_size_t, size: c_size_t
) -> Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]]:
    """`aligned_alloc(3)`. `size` has to be a multiple of `alignment`."""
    return external_call[
        "aligned_alloc",
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]],
    ](alignment, size)


@inline(.always)
def free[T: AnyType, //](ptr: MutPointer[T, _]):
    """`free(3)`, for memory from C: `malloc` here, or a C library."""
    # The standard library's declaration, whose attributes have to match too.
    __mlir_op.`pop.external_call`[
        func=__mlir_attr[`"free" : !kgen.string`],
        _type=None,
        argAttrs=__mlir_attr.`[{llvm.allocptr}]`,
        funcAttrs=__mlir_attr.`[["allockind", "4"], ["alloc-family", "malloc"]]`,
    ](ptr.unsafe_bitcast[NoneType]())


@inline(.always)
def exit(status: c_int) -> Never:
    """`exit(3)`: runs the `atexit` functions first, unlike `_exit`."""
    external_call["exit", Never](status)
