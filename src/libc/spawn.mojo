"""Starting programs: spawn.h.

The attributes and file actions are buffers: 336 and 80 bytes on Linux, and 8
each on macOS.
"""

from std.ffi import CStringSpan, c_int, c_short, external_call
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
