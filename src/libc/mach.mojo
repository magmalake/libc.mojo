"""Mach calls, macOS only: mach/mach_host.h, mach/vm_map.h, mach/task.h
and mach/mach_time.h.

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


@inline(.always)
def mach_absolute_time() -> UInt64:
    """A clock that stops during sleep, in ticks: see `mach_timebase_info`."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "mach_absolute_time is only on macOS"
    return external_call["mach_absolute_time", UInt64]()


@inline(.always)
def mach_timebase_info[T: AnyType, //](info: MutPointer[T, _]) -> c_int:
    """`info` is two `c_uint`s: ticks times the first, divided by the second,
    are nanoseconds."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "mach_timebase_info is only on macOS"
    return external_call["mach_timebase_info", c_int](info)


@inline(.always)
def task_set_exception_ports(
    task: c_uint, mask: c_uint, port: c_uint, behavior: c_int, flavor: c_int
) -> c_int:
    comptime assert (
        CompilationTarget.is_macos()
    ), "task_set_exception_ports is only on macOS"
    return external_call["task_set_exception_ports", c_int](
        task, mask, port, behavior, flavor
    )
