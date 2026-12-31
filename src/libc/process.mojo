"""Processes and signals: unistd.h, signal.h, sys/wait.h, sys/resource.h and
sys/prctl.h."""

from std.ffi import (
    CStringSpan,
    c_char,
    c_int,
    c_long,
    c_pid_t,
    c_size_t,
    c_uint,
    c_ulong,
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


# These belong in other modules by their C header, which import them from here.
# They were released here, so they stay: see tests/layout.sh.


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


@inline(.always)
def setenv(
    name: CStringSpan[_], value: CStringSpan[_], overwrite: c_int
) -> c_int:
    return external_call["setenv", c_int](name, value, overwrite)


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
def system(command: CStringSpan[_]) -> c_int:
    return external_call["system", c_int](command)


@inline(.always)
def strerror(code: c_int) -> ImmPointer[c_char, ImmUnsafeUntrackedOrigin]:
    return external_call[
        "strerror", ImmPointer[c_char, ImmUnsafeUntrackedOrigin]
    ](code)


@inline(.always)
def getauxval(type: c_ulong) -> c_ulong:
    """`getauxval(3)`, Linux only."""
    comptime assert CompilationTarget.is_linux(), "getauxval is only on Linux"
    return external_call["getauxval", c_ulong](type)


@inline(.always)
def gethostname[T: AnyType, //](name: MutPointer[T, _], len: c_size_t) -> c_int:
    return external_call["gethostname", c_int](name, len)


@inline(.always)
def sysconf(name: c_int) -> c_long:
    return external_call["sysconf", c_long](name)


@inline(.always)
def sysctlbyname[
    T: AnyType, S: AnyType, //
](
    name: CStringSpan[_], old: MutPointer[T, _], old_size: MutPointer[S, _]
) -> c_int:
    """`sysctlbyname(3)`, macOS only: reads a value. `old_size` is a `size_t`:
    the room in `old`, then the size written. `old` can't be NULL here: the
    standard library declares a plain pointer."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "sysctlbyname is only on macOS"
    return external_call["sysctlbyname", c_int](
        name,
        old,
        old_size,
        Optional[MutPointer[NoneType, MutUnsafeUntrackedOrigin]](None),
        c_size_t(0),
    )
