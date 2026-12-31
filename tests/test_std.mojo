"""Builds one program with this package's declarations and the standard
library's. Mojo rejects a program whose declarations of a symbol differ, so if
this file compiles, they agree. Nothing here is called: running it only shows
that it was built.

The standard library's functions are private modules, so this test may need
new import paths when the compiler version moves. The package itself doesn't.
"""

import libc
from std.ffi import CStringSpan, c_char, c_int, c_uint, c_ulong, get_errno
from std.net._sys import unix
from std.os import (
    chdir,
    getenv,
    getuid,
    link,
    listdir,
    lstat,
    mkdir,
    remove,
    rmdir,
    setenv,
    stat,
    symlink,
)
from std.pathlib import cwd
from std.sys import argv
from std.sys import _libc as std_libc
from std.sys._libc_errno import ErrNo
from std.sys.info import CompilationTarget
from std.sys.libc import _pthread
from std.time import perf_counter_ns, sleep

# Untracked, so that one buffer can be passed for every argument.
comptime Bytes = MutPointer[UInt8, MutUnsafeUntrackedOrigin]


def ours(p: Bytes, mut s: String) raises -> Int:
    var i = c_int(0)
    var q = p.unsafe_bitcast[c_int]()
    var n = 0
    n += Int(libc.open(s.as_c_string_span(), i, i))
    n += libc.read(i, p, 1) + libc.write(i, p, 1)
    n += Int(libc.close(i) + libc.dup(i) + libc.dup2(i, i) + libc.pipe(p))
    n += Int(libc.fcntl(i, i, i) + libc.isatty(i))
    n += Int(libc.unlink(s.as_c_string_span()))
    n += Int(libc.socket(i, i, i) + libc.socketpair(i, i, i, p))
    n += Int(libc.bind(i, p, 1) + libc.listen(i, i) + libc.connect(i, p, 1))
    n += Int(libc.accept(i) + libc.accept(i, p, q))
    n += libc.send(i, p, 1, i) + libc.recv(i, p, 1, i)
    n += libc.sendto(i, p, 1, i, p, 1) + libc.recvfrom(i, p, 1, i, p, q)
    n += Int(libc.shutdown(i, i) + libc.getsockname(i, p, q))
    n += Int(libc.getpeername(i, p, q) + libc.setsockopt(i, i, i, p, 1))
    n += Int(libc.getsockopt(i, i, i, p, q) + libc.poll(p, 1, i))
    n += Int(libc.mmap(1, i, i, i, 0)) + Int(libc.mmap(p, 1, i, i, i, 0))
    n += Int(libc.munmap(p, 1) + libc.msync(p, 1, i))
    n += Int(libc.clock_gettime(i, p) + libc.nanosleep(p))
    n += Int(libc.nanosleep(p, p) + libc.fork() + libc.waitpid(i, p, i))
    n += Int(libc.kill(i, i)) + Int(libc.strerror(i))
    n += Int(libc.pthread_mutex_init(p) + libc.pthread_mutex_lock(p))
    n += Int(libc.pthread_mutex_trylock(p) + libc.pthread_mutex_unlock(p))
    n += Int(libc.pthread_mutex_destroy(p) + libc.pthread_cond_init(p))
    n += Int(libc.pthread_cond_wait(p, p) + libc.pthread_cond_signal(p))
    n += Int(libc.pthread_cond_timedwait(p, p, p))
    n += Int(libc.pthread_cond_broadcast(p) + libc.pthread_cond_destroy(p))
    var z = CStringSpan(unsafe_from_ptr=p.unsafe_bitcast[c_char]())
    var f = libc.fopen(z, z)
    n += Int(libc.fclose(f) + libc.fflush(f))
    n += Int(libc.execvp(z, p) + libc.setrlimit(i, p))
    n += Int(libc.realpath(z, p)) + Int(libc.getcwd(p, 1))
    n += Int(libc.getuid()) + Int(libc.symlink(z, z))
    n += Int(libc.chdir(z))
    n += Int(libc.setenv(z, z, i)) + Int(Bool(libc.getenv(z)))
    n += Int(libc.link(z, z))
    n += Int(Bool(libc.dlsym(f, z)))
    n += Int(libc.mkdir(z, 0) + libc.rmdir(z)) + Int(libc.lseek(i, 0, i))
    n += Int(
        libc.stat(z, p) + libc.lstat(z, p) + libc.posix_spawnp(p, z, p, p, p, p)
    )
    if case .some(dir) = libc.opendir(z):
        n += Int(Bool(libc.readdir(dir))) + Int(libc.closedir(dir))
    n += Int(libc.errno_location()[])
    libc.free(p)
    if n == 54321:
        libc.exit(1)
    comptime if CompilationTarget.is_linux():
        n += Int(libc.accept4(i, i) + libc.accept4(i, p, q, i))
        n += Int(libc.epoll_create1(i) + libc.epoll_ctl(i, i, i, p))
        n += Int(libc.epoll_wait(i, p, i, i) + libc.eventfd(1, i))
        n += Int(libc.timerfd_create(i, i) + libc.timerfd_settime(i, i, p))
        n += Int(libc.timerfd_settime(i, i, p, p))
        n += Int(libc.prctl(i, c_ulong(1)))
    else:
        n += Int(libc.kqueue() + libc.sysctlbyname(z, p, p))
        n += Int(libc.clock_gettime_nsec_np(i))
        n += Int(libc.kevent(i, Optional(p), i, Optional(p), i, Optional(p)))
    if n == 12345:
        libc._exit(1)
    return n


def theirs(p: Bytes, mut s: String) raises -> Int:
    var i = c_int(0)
    var q = p.unsafe_bitcast[c_int]()
    var v = p.unsafe_bitcast[NoneType]()
    var addr = p.unsafe_bitcast[unix.sockaddr]()
    var len = p.unsafe_bitcast[c_uint]()
    var n = 0
    with open(s, "rw") as f:  # open, read, write, lseek, close
        f.write_bytes(f.read_bytes(1))
    print(listdir(s)[0])
    remove(s)
    link(s, s)
    sleep(0.1)
    print(ErrNo(1))
    var f = std_libc.fdopen(i, s.as_c_string_span())
    n += Int(std_libc.fclose(f) + std_libc.fflush(f))
    n += Int(setenv(s, s)) + cwd().__fspath__().byte_length()
    chdir(s)
    symlink(s, s)
    n += getuid() + getenv(s).byte_length()
    mkdir(s)
    rmdir(s)
    n += stat(s).st_size + lstat(s).st_size + Int(perf_counter_ns())
    with open(s, "r") as file:
        n += Int(file.seek(0))
    n += Int(get_errno().value)
    std_libc.free(v)
    if n == 54321:
        std_libc.exit(1)
    var text = p.unsafe_bitcast[c_char]()
    n += Int(Bool(std_libc.realpath(s.as_c_string_span(), text)))
    n += Int(Bool(std_libc.dlsym(f, text)))
    var argv = p.unsafe_bitcast[Optional[ImmPointer[c_char, ImmStaticOrigin]]]()
    n += Int(std_libc.execvp(text, argv))
    var spans = p.unsafe_bitcast[Optional[CStringSpan[ImmStaticOrigin]]]()
    n += Int(
        std_libc.posix_spawnp(
            q, s.as_c_string_span(), spans, std_libc._get_environ()
        )
    )
    n += Int(std_libc.setrlimit(i, p.unsafe_bitcast[std_libc.rlimit]()))
    n += Int(std_libc.close(i) + std_libc.dup(i) + std_libc.dup2(i, i))
    n += Int(std_libc.pipe(q) + std_libc.fcntl(i, i, i))
    n += Int(unix.socket(i, i, i) + unix.bind(i, addr, 1))
    n += Int(unix.socketpair(i, i, i, p.unsafe_bitcast[Array[c_int, 2]]()))
    n += Int(unix.listen(i, i) + unix.connect(i, addr, 1))
    n += Int(unix.accept(i, Optional(addr), Optional(len)))
    n += unix.send(i, p, 1, i) + unix.recv(i, p, 1, i)
    n += unix.sendto(i, p, 1, i, addr, 1)
    n += unix.recvfrom(i, p, 1, i, Optional(addr), Optional(len))
    n += Int(unix.shutdown(i, i) + unix.getsockname(i, addr, len))
    n += Int(unix.getpeername(i, addr, len) + unix.setsockopt(i, i, i, v, 1))
    n += Int(unix.getsockopt(i, i, i, v, len))
    n += Int(unix.poll(p.unsafe_bitcast[unix.pollfd](), 1, i))
    n += Int(std_libc.mmap(Optional(v), 1, i, i, i, 0))
    n += Int(std_libc.munmap(v, 1) + std_libc.msync(v, 1, i))
    n += Int(std_libc.fork() + std_libc.waitpid(i, q, i) + std_libc.kill(i, i))
    var m = p.unsafe_bitcast[_pthread.pthread_mutex_t]()
    var ma = p.unsafe_bitcast[_pthread.pthread_mutexattr_t]()
    var c = p.unsafe_bitcast[_pthread.pthread_cond_t]()
    var ca = p.unsafe_bitcast[_pthread.pthread_condattr_t]()
    n += Int(_pthread.pthread_mutexattr_init(ma))
    n += Int(_pthread.pthread_mutex_init(m, ma))
    n += Int(_pthread.pthread_mutexattr_destroy(ma))
    n += Int(_pthread.pthread_mutex_lock(m) + _pthread.pthread_mutex_trylock(m))
    n += Int(_pthread.pthread_mutex_unlock(m))
    n += Int(_pthread.pthread_mutex_destroy(m))
    n += Int(_pthread.pthread_condattr_init(ca))
    n += Int(_pthread.pthread_cond_init(c, ca))
    n += Int(_pthread.pthread_condattr_destroy(ca))
    n += Int(_pthread.pthread_cond_wait(c, m))
    n += Int(_pthread.pthread_cond_signal(c))
    n += Int(_pthread.pthread_cond_broadcast(c))
    n += Int(_pthread.pthread_cond_destroy(c))
    comptime if CompilationTarget.is_linux():
        from std.net._sys import linux
        from std.sys import _epoll

        var a = p.unsafe_bitcast[linux.sockaddr]()
        n += Int(linux.accept4(i, Optional(a), Optional(len), i))
        n += Int(_epoll.epoll_create1(i))
        var ev = p.unsafe_bitcast[_epoll.epoll_event]()
        n += Int(_epoll.epoll_ctl(i, i, i, Optional(ev)))
        n += Int(_epoll.epoll_wait(i, ev, i, i) + std_libc.eventfd(1, i))
        n += Int(std_libc.timerfd_create(i, i) + std_libc.prctl(i, 1))
        var its = p.unsafe_bitcast[std_libc.itimerspec]()
        n += Int(std_libc.timerfd_settime(i, i, its, Optional(its)))
    else:
        from std.sys._kqueue import macos
        from std.sys.info import _macos_version

        n += _macos_version()[0]

        n += Int(macos.kqueue())
        var ev = p.unsafe_bitcast[macos.kevent_s]()
        var ts = p.unsafe_bitcast[std_libc.timespec]()
        n += Int(
            macos.kevent(i, Optional(ev), i, Optional(ev), i, Optional(ts))
        )
    if n == 12345:
        std_libc._exit(1)
    return n


def main() raises:
    var room = List[UInt64](length=64, fill=0)
    var p = Bytes(unsafe_from_address=Int(room.unsafe_ptr()))
    var s = String("/nonexistent")
    # Compiled because the compiler can't tell they are never reached.
    if len(argv()) == 98:
        print(ours(p, s))
    if len(argv()) == 99:
        print(theirs(p, s))
    _ = room^
    print("libc and the standard library agree")
