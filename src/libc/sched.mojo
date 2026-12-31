"""Scheduling: sched.h."""

from std.ffi import c_int, c_pid_t, c_size_t, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def sched_yield() -> c_int:
    return external_call["sched_yield", c_int]()


@inline(.always)
def sched_getaffinity[
    T: AnyType, //
](pid: c_pid_t, size: c_size_t, cpus: MutPointer[T, _]) -> c_int:
    """`sched_getaffinity(2)`, Linux only."""
    comptime assert (
        CompilationTarget.is_linux()
    ), "sched_getaffinity is only on Linux"
    return external_call["sched_getaffinity", c_int](pid, size, cpus)


@inline(.always)
def sched_setaffinity[
    T: AnyType, //
](pid: c_pid_t, size: c_size_t, cpus: ImmPointer[T, _]) -> c_int:
    """`sched_setaffinity(2)`, Linux only."""
    comptime assert (
        CompilationTarget.is_linux()
    ), "sched_setaffinity is only on Linux"
    return external_call["sched_setaffinity", c_int](pid, size, cpus)
