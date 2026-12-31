"""Files and descriptors: unistd.h, fcntl.h, sys/stat.h, sys/ioctl.h and
sys/statvfs.h."""

from std.ffi import (
    CStringSpan,
    c_char,
    c_int,
    c_size_t,
    c_ssize_t,
    c_uint,
    c_ulong,
    external_call,
)
from std.sys.info import CompilationTarget

from .types import off_t


@inline(.always)
def open[
    *Ts: TrivialRegisterPassable
](path: CStringSpan[_], flags: c_int, *mode: *Ts) -> c_int:
    """`open(2)`. Pass a `c_int` mode with `O_CREAT`."""
    return external_call["open", c_int, num_fixed_args=2](path, flags, *mode)


@inline(.always)
def read[
    T: AnyType, //
](fd: c_int, buf: MutPointer[T, _], count: c_size_t) -> c_ssize_t:
    return external_call["read", c_ssize_t](fd, buf, count)


@inline(.always)
def write[
    T: AnyType, //
](fd: c_int, buf: ImmPointer[T, _], count: c_size_t) -> c_ssize_t:
    return external_call["write", c_ssize_t](fd, buf, count)


@inline(.always)
def close(fd: c_int) -> c_int:
    return external_call["close", c_int](fd)


@inline(.always)
def dup(fd: c_int) -> c_int:
    return external_call["dup", c_int](fd)


@inline(.always)
def dup2(fd: c_int, to: c_int) -> c_int:
    return external_call["dup2", c_int](fd, to)


@inline(.always)
def pipe[T: AnyType, //](fds: MutPointer[T, _]) -> c_int:
    """`pipe(2)`. `fds` has room for two `c_int`s: read end, write end."""
    return external_call["pipe", c_int](fds)


@inline(.always)
def fcntl[
    *Ts: TrivialRegisterPassable
](fd: c_int, cmd: c_int, *args: *Ts) -> c_int:
    """`fcntl(2)`. Variadic after `cmd`: a `c_int`, or a pointer for locks."""
    return external_call["fcntl", c_int, num_fixed_args=2](fd, cmd, *args)


@inline(.always)
def ioctl[
    *Ts: TrivialRegisterPassable
](fd: c_int, request: c_ulong, *args: *Ts) -> c_int:
    """`ioctl(2)`. Variadic after `request`."""
    return external_call["ioctl", c_int, num_fixed_args=2](fd, request, *args)


@inline(.always)
def ftruncate(fd: c_int, length: off_t) -> c_int:
    return external_call["ftruncate", c_int](fd, length)


@inline(.always)
def isatty(fd: c_int) -> c_int:
    return external_call["isatty", c_int](fd)


@inline(.always)
def rename(old: CStringSpan[_], new: CStringSpan[_]) -> c_int:
    return external_call["rename", c_int](old, new)


@inline(.always)
def unlink(path: CStringSpan[_]) -> c_int:
    return external_call["unlink", c_int](path)


@inline(.always)
def statvfs[
    T: AnyType, //
](path: CStringSpan[_], buf: MutPointer[T, _]) -> c_int:
    """`statvfs(3)`. `buf` is a `struct statvfs`: 112 bytes on Linux x86-64
    and arm64, 64 on macOS."""
    return external_call["statvfs", c_int](path, buf)


@inline(.always)
def utimes[
    T: AnyType, o: ImmOrigin, //
](path: CStringSpan[_], times: Optional[ImmPointer[T, o]]) -> c_int:
    """`utimes(2)`. `times` is two `struct timeval`s; `None` means now."""
    return external_call["utimes", c_int](path, times)


@inline(.always)
def utimes(path: CStringSpan[_]) -> c_int:
    """`utimes(2)` with no times: sets both to now."""
    return external_call["utimes", c_int](
        path, Optional[ImmPointer[NoneType, ImmUnsafeUntrackedOrigin]](None)
    )


@inline(.always)
def access(path: CStringSpan[_], mode: c_int) -> c_int:
    return external_call["access", c_int](path, mode)


@inline(.always)
def chdir(path: CStringSpan[_]) -> c_int:
    return external_call["chdir", c_int](path)


@inline(.always)
def chmod(path: CStringSpan[_], mode: c_uint) -> c_int:
    return external_call["chmod", c_int](path, mode)


@inline(.always)
def creat(path: CStringSpan[_], mode: c_uint) -> c_int:
    return external_call["creat", c_int](path, mode)


@inline(.always)
def flock(fd: c_int, operation: c_int) -> c_int:
    return external_call["flock", c_int](fd, operation)


@inline(.always)
def getcwd[T: AnyType, //](buf: MutPointer[T, _], size: c_size_t) -> Bool:
    """`getcwd(3)`: writes the path to `buf`. False on failure, where C returns
    NULL."""
    var r = external_call[
        "getcwd", Optional[Pointer[c_char, MutUnsafeUntrackedOrigin]]
    ](buf, size)
    return Bool(r)


@inline(.always)
def link(old: CStringSpan[_], new: CStringSpan[_]) -> c_int:
    return external_call["link", c_int](old, new)


@inline(.always)
def mkdtemp[T: AnyType, //](template: MutPointer[T, _]) -> Bool:
    """`mkdtemp(3)`: makes a directory and writes its name over the final
    `XXXXXX` of `template`. False on failure, where C returns NULL."""
    var r = external_call[
        "mkdtemp", Optional[Pointer[c_char, MutUnsafeUntrackedOrigin]]
    ](template)
    return Bool(r)


@inline(.always)
def openat[
    *Ts: TrivialRegisterPassable
](dir: c_int, path: CStringSpan[_], flags: c_int, *args: *Ts) -> c_int:
    """`openat(2)`. Variadic after `flags`: the mode, as a `c_int`."""
    return external_call["openat", c_int, num_fixed_args=3](
        dir, path, flags, *args
    )


@inline(.always)
def pipe2[T: AnyType, //](fds: MutPointer[T, _], flags: c_int) -> c_int:
    """`pipe2(2)`, Linux only. `fds` has room for two `c_int`s."""
    comptime assert CompilationTarget.is_linux(), "pipe2 is only on Linux"
    return external_call["pipe2", c_int](fds, flags)


@inline(.always)
def readlink[
    T: AnyType, //
](path: CStringSpan[_], buf: MutPointer[T, _], size: c_size_t) -> c_ssize_t:
    """`readlink(2)`. What it writes has no NUL at the end."""
    return external_call["readlink", c_ssize_t](path, buf, size)


@inline(.always)
def realpath[
    T: AnyType, //
](path: CStringSpan[_], resolved: MutPointer[T, _]) -> Bool:
    """`realpath(3)`. `resolved` has room for `PATH_MAX` bytes: 4096 on Linux
    and 1024 on macOS. False on failure, where C returns NULL."""
    var r = external_call[
        "realpath", Optional[Pointer[c_char, MutUnsafeUntrackedOrigin]]
    ](path, resolved)
    return Bool(r)


@inline(.always)
def statfs[
    T: AnyType, //
](path: CStringSpan[_], buf: MutPointer[T, _]) -> c_int:
    """`statfs(2)`. `buf` is a `struct statfs`: 120 bytes on Linux, 2168 on
    macOS."""
    return external_call["statfs", c_int](path, buf)


@inline(.always)
def umask(mask: c_uint) -> c_uint:
    return external_call["umask", c_uint](mask)


@inline(.always)
def symlink(target: CStringSpan[_], path: CStringSpan[_]) -> c_int:
    return external_call["symlink", c_int](target, path)


@inline(.always)
def pread[
    T: AnyType, //
](
    fd: c_int, buf: MutPointer[T, _], count: c_size_t, offset: off_t
) -> c_ssize_t:
    return external_call["pread", c_ssize_t](fd, buf, count, offset)


@inline(.always)
def pwrite[
    T: AnyType, //
](
    fd: c_int, buf: ImmPointer[T, _], count: c_size_t, offset: off_t
) -> c_ssize_t:
    return external_call["pwrite", c_ssize_t](fd, buf, count, offset)


@inline(.always)
def lseek(fd: c_int, offset: off_t, whence: c_int) -> off_t:
    # The standard library passes a struct that holds the descriptor, which is
    # 32 bits on Linux and widened to 64 on macOS.
    comptime if CompilationTarget.is_linux():
        return external_call["lseek", off_t](fd, offset, Int(whence))
    else:
        return external_call["lseek", off_t](Int(fd), offset, Int(whence))


@inline(.always)
def fsync(fd: c_int) -> c_int:
    return external_call["fsync", c_int](fd)


@inline(.always)
def stat[T: AnyType, //](path: CStringSpan[_], buf: MutPointer[T, _]) -> c_int:
    """`stat(2)`. `buf` is a `struct stat`: 144 bytes on Linux x86-64 and macOS,
    and 128 on Linux arm64. On Linux this calls `__xstat`, as the standard
    library does: glibc before 2.33 has no `stat` to link to."""
    comptime if CompilationTarget.is_linux():
        return external_call["__xstat", c_int](c_int(0), path, buf)
    else:
        return external_call["stat", c_int](path, buf)


@inline(.always)
def lstat[T: AnyType, //](path: CStringSpan[_], buf: MutPointer[T, _]) -> c_int:
    """`lstat(2)`: `stat`, for a symbolic link itself."""
    comptime if CompilationTarget.is_linux():
        return external_call["__lxstat", c_int](c_int(0), path, buf)
    else:
        return external_call["lstat", c_int](path, buf)


@inline(.always)
def fstat[T: AnyType, //](fd: c_int, buf: MutPointer[T, _]) -> c_int:
    """`fstat(2)`: `stat`, for an open file."""
    comptime if CompilationTarget.is_linux():
        return external_call["__fxstat", c_int](c_int(0), fd, buf)
    else:
        return external_call["fstat", c_int](fd, buf)


@inline(.always)
def mkdir(path: CStringSpan[_], mode: c_uint) -> c_int:
    return external_call["mkdir", c_int](path, Int(mode))


@inline(.always)
def rmdir(path: CStringSpan[_]) -> c_int:
    return external_call["rmdir", c_int](path)


@inline(.always)
def unlinkat(dir: c_int, path: CStringSpan[_], flags: c_int) -> c_int:
    return external_call["unlinkat", c_int](dir, path, flags)
