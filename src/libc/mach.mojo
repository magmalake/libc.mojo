"""Mach calls, macOS only: mach/mach_host.h and mach/vm_map.h.

A port is a `c_uint`.
"""

from std.ffi import c_int, c_size_t, c_uint, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def mach_host_self() -> c_uint:
    comptime assert (
        CompilationTarget.is_macos()
    ), "mach_host_self is only on macOS"
    return external_call["mach_host_self", c_uint]()


@inline(.always)
def task_self_trap() -> c_uint:
    """This process's task port, `mach_task_self()` in C."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "task_self_trap is only on macOS"
    return external_call["task_self_trap", c_uint]()


@inline(.always)
def host_processor_info[
    N: AnyType, I: AnyType, C: AnyType, //
](
    host: c_uint,
    flavor: c_int,
    processors: MutPointer[N, _],
    info: MutPointer[I, _],
    count: MutPointer[C, _],
) -> c_int:
    """`info` receives the address of `count` 32-bit numbers, which the caller
    frees with `vm_deallocate`."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "host_processor_info is only on macOS"
    return external_call["host_processor_info", c_int](
        host, flavor, processors, info, count
    )


@inline(.always)
def host_statistics64[
    I: AnyType, C: AnyType, //
](
    host: c_uint, flavor: c_int, info: MutPointer[I, _], count: MutPointer[C, _]
) -> c_int:
    """`count` is a `c_uint`: the room in `info` in 32-bit numbers, then how
    many were written."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "host_statistics64 is only on macOS"
    return external_call["host_statistics64", c_int](host, flavor, info, count)


@inline(.always)
def vm_deallocate(task: c_uint, address: c_size_t, size: c_size_t) -> c_int:
    """`address` is an integer in C too."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "vm_deallocate is only on macOS"
    return external_call["vm_deallocate", c_int](task, address, size)
