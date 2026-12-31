"""Processes and signals: unistd.h, signal.h, sys/wait.h, sys/resource.h and
sys/prctl.h."""

from std.ffi import (
    CStringSpan,
    c_int,
    c_long,
    c_pid_t,
    c_uint,
    c_ulong,
    external_call,
)
from std.sys.info import CompilationTarget

# Here until 0.1.3, and still importable from here.
from .dlfcn import dlsym  # noqa: unused-import
from .sched import sched_getaffinity, sched_setaffinity  # noqa: unused-import
from .stdlib import setenv, strtod, system  # noqa: unused-import
from .string import strerror  # noqa: unused-import
from .system import getauxval, gethostname  # noqa: unused-import
from .system import sysconf, sysctlbyname  # noqa: unused-import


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


@inline(.always)
def execv[
    T: AnyType, //
](path: CStringSpan[_], argv: ImmPointer[T, _]) -> c_int:
    """`execv(3)`. `argv` is an array of C strings that ends with NULL."""
    return external_call["execv", c_int](path, argv)


@inline(.always)
def execve[
    T: AnyType, E: AnyType, //
](
    path: CStringSpan[_], argv: ImmPointer[T, _], envp: ImmPointer[E, _]
) -> c_int:
    """`execve(2)`. `argv` and `envp` are arrays of C strings that end with
    NULL."""
    return external_call["execve", c_int](path, argv, envp)


@inline(.always)
def execvp[
    T: AnyType, //
](file: CStringSpan[_], argv: ImmPointer[T, _]) -> c_int:
    """`execvp(3)`. `argv` is an array of C strings that ends with NULL."""
    return external_call["execvp", c_int](file, argv)


@inline(.always)
def setpgid(pid: c_pid_t, pgid: c_pid_t) -> c_int:
    return external_call["setpgid", c_int](pid, pgid)


@inline(.always)
def setpriority(which: c_int, who: c_uint, priority: c_int) -> c_int:
    return external_call["setpriority", c_int](which, who, priority)


@inline(.always)
def wait4[
    T: AnyType, U: AnyType, //
](
    pid: c_pid_t,
    status: MutPointer[T, _],
    options: c_int,
    usage: MutPointer[U, _],
) -> c_pid_t:
    """`wait4(2)`. `status` is a `c_int` and `usage` a `struct rusage`, 144
    bytes."""
    return external_call["wait4", c_pid_t](
        pid, Optional(status), options, Optional(usage)
    )


@inline(.always)
def getrusage[T: AnyType, //](who: c_int, usage: MutPointer[T, _]) -> c_int:
    """`getrusage(2)`. `usage` is a `struct rusage`, 144 bytes."""
    return external_call["getrusage", c_int](who, usage)


@inline(.always)
def getrlimit[
    T: AnyType, //
](resource: c_int, limit: MutPointer[T, _]) -> c_int:
    """`getrlimit(2)`. `limit` is two `UInt64`s: the soft limit, then the hard
    one."""
    return external_call["getrlimit", c_int](resource, limit)


@inline(.always)
def setrlimit[
    T: AnyType, //
](resource: c_int, limit: ImmPointer[T, _]) -> c_int:
    return external_call["setrlimit", c_int](resource, limit)


@inline(.always)
def sigaction[T: AnyType, //](sig: c_int, action: ImmPointer[T, _]) -> c_int:
    """`sigaction(2)`, without the previous action. `action` is a `struct
    sigaction`: all zero is the default action."""
    return external_call["sigaction", c_int](
        sig,
        Optional(action),
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def sigaction[
    T: AnyType, O: AnyType, //
](sig: c_int, action: ImmPointer[T, _], old: MutPointer[O, _]) -> c_int:
    return external_call["sigaction", c_int](
        sig, Optional(action), Optional(old)
    )


@inline(.always)
def sigprocmask[T: AnyType, //](how: c_int, set: ImmPointer[T, _]) -> c_int:
    """`sigprocmask(2)`, without the previous mask. `set` is a `sigset_t`: 128
    bytes on Linux, 4 on macOS."""
    return external_call["sigprocmask", c_int](
        how,
        Optional(set),
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def sigprocmask[
    T: AnyType, O: AnyType, //
](how: c_int, set: ImmPointer[T, _], old: MutPointer[O, _]) -> c_int:
    return external_call["sigprocmask", c_int](
        how, Optional(set), Optional(old)
    )


@inline(.always)
def syscall[*Ts: TrivialRegisterPassable](number: c_long, *args: *Ts) -> c_long:
    """`syscall(2)`, Linux only. Variadic after `number`."""
    comptime assert CompilationTarget.is_linux(), "syscall is only on Linux"
    return external_call["syscall", c_long, num_fixed_args=1](number, *args)


@inline(.always)
def alarm(seconds: c_uint) -> c_uint:
    return external_call["alarm", c_uint](seconds)


@inline(.always)
def getuid() -> c_uint:
    return external_call["getuid", c_uint]()


@inline(.always)
def ns_get_environ() -> Pointer[UInt64, MutUnsafeUntrackedOrigin]:
    """`_NSGetEnviron`, macOS only (crt_externs.h): where the address of
    `environ` is."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "ns_get_environ is only on macOS"
    return external_call[
        "_NSGetEnviron", Pointer[UInt64, MutUnsafeUntrackedOrigin]
    ]()


@inline(.always)
def proc_listpids[
    T: AnyType, //
](type: c_uint, info: c_uint, buf: MutPointer[T, _], size: c_int) -> c_int:
    """`proc_listpids`, macOS only (libproc.h)."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "proc_listpids is only on macOS"
    return external_call["proc_listpids", c_int](type, info, buf, size)


@inline(.always)
def raise_(sig: c_int) -> c_int:
    """`raise(3)`. `raise` is a Mojo keyword."""
    return external_call["raise", c_int](sig)


@inline(.always)
def sigaltstack[T: AnyType, //](stack: ImmPointer[T, _]) -> c_int:
    """`sigaltstack(2)`, without the previous stack. `stack` is a `stack_t`, 24
    bytes, whose fields are in a different order on Linux and macOS."""
    return external_call["sigaltstack", c_int](
        Optional(stack),
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
    )


@inline(.always)
def sigaltstack[
    T: AnyType, O: AnyType, //
](stack: ImmPointer[T, _], old: MutPointer[O, _]) -> c_int:
    return external_call["sigaltstack", c_int](Optional(stack), Optional(old))


@inline(.always)
def prctl[*Ts: TrivialRegisterPassable](option: c_int, *args: *Ts) -> c_int:
    """`prctl(2)`, Linux only. Variadic after `option`: `c_ulong`s or pointers.
    """
    comptime assert CompilationTarget.is_linux(), "prctl is only on Linux"
    return external_call["prctl", c_int, num_fixed_args=1](option, *args)
