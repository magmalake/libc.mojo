"""Starting programs: spawn.h.

The attributes and file actions are buffers: 336 and 80 bytes on Linux, and 8
each on macOS.
"""

from std.ffi import CStringSpan, c_int, c_short, c_uint, external_call
from std.sys.info import CompilationTarget


@inline(.always)
def posix_spawn[
    P: AnyType, F: AnyType, A: AnyType, T: AnyType, E: AnyType, //
](
    pid: MutPointer[P, _],
    path: CStringSpan[_],
    actions: ImmPointer[F, _],
    attr: ImmPointer[A, _],
    argv: ImmPointer[T, _],
    envp: ImmPointer[E, _],
) -> c_int:
    """`posix_spawn(3)`. `pid` receives a `c_int`."""
    return external_call["posix_spawn", c_int](
        pid, path, Optional(actions), Optional(attr), argv, envp
    )


@inline(.always)
def posix_spawnattr_init[T: AnyType, //](attr: MutPointer[T, _]) -> c_int:
    return external_call["posix_spawnattr_init", c_int](attr)


@inline(.always)
def posix_spawnattr_destroy[T: AnyType, //](attr: MutPointer[T, _]) -> c_int:
    return external_call["posix_spawnattr_destroy", c_int](attr)


@inline(.always)
def posix_spawnattr_setflags[
    T: AnyType, //
](attr: MutPointer[T, _], flags: c_short) -> c_int:
    return external_call["posix_spawnattr_setflags", c_int](attr, flags)


@inline(.always)
def posix_spawnattr_setsigdefault[
    T: AnyType, S: AnyType, //
](attr: MutPointer[T, _], set: ImmPointer[S, _]) -> c_int:
    return external_call["posix_spawnattr_setsigdefault", c_int](attr, set)


@inline(.always)
def posix_spawnattr_setsigmask[
    T: AnyType, S: AnyType, //
](attr: MutPointer[T, _], set: ImmPointer[S, _]) -> c_int:
    return external_call["posix_spawnattr_setsigmask", c_int](attr, set)


@inline(.always)
def posix_spawn_file_actions_init[
    T: AnyType, //
](actions: MutPointer[T, _]) -> c_int:
    return external_call["posix_spawn_file_actions_init", c_int](actions)


@inline(.always)
def posix_spawn_file_actions_destroy[
    T: AnyType, //
](actions: MutPointer[T, _]) -> c_int:
    return external_call["posix_spawn_file_actions_destroy", c_int](actions)


@inline(.always)
def posix_spawn_file_actions_addinherit_np[
    T: AnyType, //
](actions: MutPointer[T, _], fd: c_int) -> c_int:
    """Keeps `fd` open in the child. Only on macOS."""
    comptime assert (
        CompilationTarget.is_macos()
    ), "addinherit_np is only on macOS"
    return external_call["posix_spawn_file_actions_addinherit_np", c_int](
        actions, fd
    )


@inline(.always)
def posix_spawnp[
    P: AnyType, F: AnyType, A: AnyType, T: AnyType, E: AnyType, //
](
    pid: MutPointer[P, _],
    file: CStringSpan[_],
    actions: ImmPointer[F, _],
    attr: ImmPointer[A, _],
    argv: ImmPointer[T, _],
    envp: ImmPointer[E, _],
) -> c_int:
    """`posix_spawnp(3)`: `posix_spawn`, but looks for `file` in `PATH`."""
    return external_call["posix_spawnp", c_int](
        pid, file, Optional(actions), Optional(attr), argv, Optional(envp)
    )


@inline(.always)
def posix_spawn_file_actions_adddup2[
    T: AnyType, //
](actions: MutPointer[T, _], fd: c_int, new: c_int) -> c_int:
    return external_call["posix_spawn_file_actions_adddup2", c_int](
        actions, fd, new
    )


@inline(.always)
def posix_spawn_file_actions_addopen[
    T: AnyType, //
](
    actions: MutPointer[T, _],
    fd: c_int,
    path: CStringSpan[_],
    flags: c_int,
    mode: c_uint,
) -> c_int:
    """Opens `path` as `fd` in the child."""
    return external_call["posix_spawn_file_actions_addopen", c_int](
        actions, fd, path, flags, mode
    )


@inline(.always)
def posix_spawn_file_actions_addclose[
    T: AnyType, //
](actions: MutPointer[T, _], fd: c_int) -> c_int:
    return external_call["posix_spawn_file_actions_addclose", c_int](
        actions, fd
    )


@inline(.always)
def posix_spawn_file_actions_addchdir_np[
    T: AnyType, //
](actions: MutPointer[T, _], path: CStringSpan[_]) -> c_int:
    """Starts the child in `path`. On Linux it needs glibc 2.29."""
    return external_call["posix_spawn_file_actions_addchdir_np", c_int](
        actions, path
    )
