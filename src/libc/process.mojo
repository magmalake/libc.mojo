"""Processes, signals and the system: unistd.h, signal.h, sys/wait.h."""

from std.ffi import (
    c_char,
    c_int,
    c_long,
    c_pid_t,
    c_size_t,
    external_call,
)
from std.sys.info import CompilationTarget


@inline(.always)
def fork() -> c_pid_t:
    return external_call["fork", c_pid_t]()


@inline(.always)
def _exit(status: c_int) -> Never:
    external_call["_exit", Never](status)


@inline(.always)
def waitpid[
    T: AnyType, //
](pid: c_pid_t, status: MutPointer[T, _], options: c_int) -> c_pid_t:
    """`waitpid(2)`. `status` is a `c_int`. It can't be NULL here: the
    standard library declares a plain pointer."""
    return external_call["waitpid", c_pid_t](pid, status, options)


@inline(.always)
def kill(pid: c_pid_t, sig: c_int) -> c_int:
    return external_call["kill", c_int](pid, sig)


@inline(.always)
def signal(sig: c_int, handler: def(c_int) thin abi("C") -> None) -> Int:
    """`signal(3)`. Returns the previous handler's address, or -1."""
    return external_call["signal", Int](sig, handler)


@inline(.always)
def getpid() -> c_pid_t:
    return external_call["getpid", c_pid_t]()


@inline(.always)
def getppid() -> c_pid_t:
    return external_call["getppid", c_pid_t]()


@inline(.always)
def gethostname[T: AnyType, //](name: MutPointer[T, _], len: c_size_t) -> c_int:
    return external_call["gethostname", c_int](name, len)


@inline(.always)
def sysconf(name: c_int) -> c_long:
    return external_call["sysconf", c_long](name)


@inline(.always)
def strerror(code: c_int) -> ImmPointer[c_char, ImmUnsafeUntrackedOrigin]:
    return external_call[
        "strerror", ImmPointer[c_char, ImmUnsafeUntrackedOrigin]
    ](code)


@inline(.always)
def proc_pidinfo[
    T: AnyType, //
](
    pid: c_int, flavor: c_int, arg: UInt64, buf: MutPointer[T, _], size: c_int
) -> c_int:
    """`proc_pidinfo`, macOS only (libproc.h)."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "proc_pidinfo is only on macOS"
    return external_call["proc_pidinfo", c_int](pid, flavor, arg, buf, size)


@inline(.always)
def ns_get_executable_path[
    T: AnyType, S: AnyType, //
](buf: MutPointer[T, _], size: MutPointer[S, _]) -> c_int:
    """`_NSGetExecutablePath`, macOS only (mach-o/dyld.h). `size` is a
    `c_uint`."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "_NSGetExecutablePath is only on macOS"
    return external_call["_NSGetExecutablePath", c_int](buf, size)
