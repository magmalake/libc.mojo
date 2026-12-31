"""Calls every function once and checks what it did."""

import libc
from std.ffi import CStringSpan, c_char, c_int, c_long, c_short, c_uint, c_ulong
from std.os import getenv, getuid as std_getuid
from std.sys.info import CompilationTarget
from std.testing import TestSuite, assert_equal, assert_false, assert_true

comptime LINUX = CompilationTarget.is_linux()
comptime AF_UNIX = c_int(1)
comptime AF_INET = c_int(2)
comptime STREAM = c_int(1)
comptime O_CREAT_RDWR = c_int(0o102 if LINUX else 0x202)
comptime MAP_ANON_SHARED = c_int(0x21 if LINUX else 0x1001)
comptime SOL_SOCKET = c_int(1 if LINUX else 0xFFFF)
comptime FIONREAD = c_ulong(0x541B if LINUX else 0x4004667F)
comptime NPROCESSORS = c_int(84 if LINUX else 58)
comptime ETIMEDOUT = c_int(110 if LINUX else 60)
comptime SO_REUSEADDR = c_int(2 if LINUX else 4)


def _loopback() -> Array[UInt8, 16]:
    """A `sockaddr_in` for 127.0.0.1, port 0."""
    var a = Array[UInt8, 16](fill=0)
    comptime if LINUX:
        a[0] = 2
    else:
        a[0] = 16
        a[1] = 2
    a[4] = 127
    a[7] = 1
    return a^


def _path(name: String) -> String:
    return String(
        getenv("TMPDIR", "/tmp"), "/libc-mojo-", libc.getpid(), "-", name
    )


def test_files() raises:
    var a = _path("a")
    var b = _path("b")
    var fd = libc.open(a.as_c_string_span(), O_CREAT_RDWR, c_int(0o600))
    assert_true(fd >= 0, "open")
    var data = [UInt8(1), UInt8(2), UInt8(3)]
    assert_equal(libc.write(fd, data.unsafe_ptr(), 3), 3)
    assert_equal(libc.ftruncate(fd, 2), 0)
    assert_equal(libc.isatty(fd), 0)
    var second = libc.dup(fd)
    assert_true(second > fd)
    assert_equal(libc.dup2(fd, second), second)
    assert_equal(libc.close(second), 0)
    assert_equal(libc.close(fd), 0)
    assert_equal(libc.close(fd), -1)
    assert_equal(libc.rename(a.as_c_string_span(), b.as_c_string_span()), 0)
    assert_equal(libc.utimes(b.as_c_string_span()), 0)
    var times: Array[Int64, 4] = [1000, 0, 2000, 0]
    assert_equal(
        libc.utimes(b.as_c_string_span(), Optional(times.unsafe_ptr())), 0
    )
    fd = libc.open(b.as_c_string_span(), c_int(0))
    var got = Array[UInt8, 8](fill=0)
    assert_equal(libc.read(fd, got.unsafe_ptr(), 8), 2)
    assert_equal(got[1], 2)
    assert_equal(libc.close(fd), 0)
    var vfs = Array[UInt64, 16](fill=0)
    assert_equal(libc.statvfs(b.as_c_string_span(), vfs.unsafe_ptr()), 0)
    assert_true(vfs[0] > 0, "block size")
    assert_equal(libc.unlink(b.as_c_string_span()), 0)
    assert_equal(libc.unlink(b.as_c_string_span()), -1)


def test_pipe_flags() raises:
    var fds: Array[c_int, 2] = [-1, -1]
    assert_equal(libc.pipe(fds.unsafe_ptr()), 0)
    assert_equal(libc.fcntl(fds[0], 1), 0)  # F_GETFD
    assert_equal(libc.fcntl(fds[0], 2, c_int(1)), 0)  # F_SETFD, FD_CLOEXEC
    assert_equal(libc.fcntl(fds[0], 1), 1)
    var byte = [UInt8(7)]
    assert_equal(libc.write(fds[1], byte.unsafe_ptr(), 1), 1)
    var waiting: Array[c_int, 1] = [-1]
    assert_equal(
        libc.ioctl(fds[0], FIONREAD, waiting.unsafe_ptr()),
        0,
    )  # a third argument that has to arrive as C's varargs do
    assert_equal(waiting[0], 1)
    assert_equal(libc.close(fds[0]) + libc.close(fds[1]), 0)


def test_sockets() raises:
    var on: Array[c_int, 1] = [1]
    var len: Array[c_uint, 1] = [16]
    var addr = _loopback()
    var server = libc.socket(AF_INET, STREAM, 0)
    assert_true(server >= 0, "socket")
    assert_equal(
        libc.setsockopt(server, SOL_SOCKET, SO_REUSEADDR, on.unsafe_ptr(), 4), 0
    )
    on[0] = 0
    len[0] = 4
    assert_equal(
        libc.getsockopt(
            server, SOL_SOCKET, SO_REUSEADDR, on.unsafe_ptr(), len.unsafe_ptr()
        ),
        0,
    )
    assert_true(on[0] != 0, "SO_REUSEADDR is set")
    assert_equal(libc.bind(server, addr.unsafe_ptr(), 16), 0)
    assert_equal(libc.listen(server, 4), 0)
    len[0] = 16
    assert_equal(
        libc.getsockname(server, addr.unsafe_ptr(), len.unsafe_ptr()), 0
    )
    for with_address in [False, True]:
        var client = libc.socket(AF_INET, STREAM, 0)
        assert_equal(libc.connect(client, addr.unsafe_ptr(), 16), 0)
        var peer = Array[UInt8, 16](fill=0)
        len[0] = 16
        var conn: c_int
        if with_address:
            conn = libc.accept(server, peer.unsafe_ptr(), len.unsafe_ptr())
        else:
            conn = libc.accept(server)
            assert_equal(
                libc.getpeername(conn, peer.unsafe_ptr(), len.unsafe_ptr()), 0
            )
        assert_true(conn >= 0, "accept")
        assert_equal(peer[4], 127)
        var ping = [UInt8(42)]
        assert_equal(libc.send(client, ping.unsafe_ptr(), 1, 0), 1)
        # struct pollfd: int fd, short events, short revents.
        var p: Array[c_short, 4] = [0, 0, 1, 0]
        p.unsafe_ptr().unsafe_bitcast[c_int]()[] = conn
        assert_equal(libc.poll(p.unsafe_ptr(), 1, 5000), 1)
        assert_equal(p[3], 1)
        var got = [UInt8(0)]
        assert_equal(libc.recv(conn, got.unsafe_ptr(), 1, 0), 1)
        assert_equal(got[0], 42)
        assert_equal(libc.shutdown(client, 1), 0)
        assert_equal(libc.recv(conn, got.unsafe_ptr(), 1, 0), 0)
        assert_equal(libc.close(conn) + libc.close(client), 0)
    comptime if LINUX:
        var client = libc.socket(AF_INET, STREAM, 0)
        assert_equal(libc.connect(client, addr.unsafe_ptr(), 16), 0)
        var conn = libc.accept4(server, 0o2000000)  # SOCK_CLOEXEC
        assert_equal(libc.fcntl(conn, 1), 1)
        assert_equal(libc.close(conn) + libc.close(client), 0)
    assert_equal(libc.close(server), 0)


def test_datagrams() raises:
    var len: Array[c_uint, 1] = [16]
    var addr = _loopback()
    var a = libc.socket(AF_INET, 2, 0)
    var b = libc.socket(AF_INET, 2, 0)
    assert_equal(libc.bind(a, addr.unsafe_ptr(), 16), 0)
    assert_equal(libc.getsockname(a, addr.unsafe_ptr(), len.unsafe_ptr()), 0)
    var x = [UInt8(9)]
    assert_equal(libc.sendto(b, x.unsafe_ptr(), 1, 0, addr.unsafe_ptr(), 16), 1)
    x[0] = 0
    assert_equal(
        libc.recvfrom(
            a, x.unsafe_ptr(), 1, 0, addr.unsafe_ptr(), len.unsafe_ptr()
        ),
        1,
    )
    assert_equal(x[0], 9)
    assert_equal(libc.close(a) + libc.close(b), 0)


def test_vectors() raises:
    var fds: Array[c_int, 2] = [-1, -1]
    assert_equal(libc.socketpair(AF_UNIX, 2, 0, fds.unsafe_ptr()), 0)
    var x: Array[UInt8, 3] = [1, 2, 3]
    var got: Array[UInt8, 8] = [0, 0, 0, 0, 0, 0, 0, 0]
    # Two struct iovecs: the last byte, then the first two.
    var base = UInt64(Int(x.unsafe_ptr()))
    var iov: Array[UInt64, 4] = [base + 2, 1, base, 2]
    assert_equal(libc.writev(fds[0], iov.unsafe_ptr(), 2), 3)
    assert_equal(libc.recv(fds[1], got.unsafe_ptr(), 8, 0), 3)
    assert_equal(Int(got[0]) * 100 + Int(got[1]) * 10 + Int(got[2]), 312)
    # struct msghdr: the iovecs' address and count are its third and fourth
    # words on Linux and macOS alike.
    var msg = Array[UInt64, 8](fill=0)
    msg[2] = UInt64(Int(iov.unsafe_ptr()))
    msg[3] = 2
    assert_equal(libc.sendmsg(fds[0], msg.unsafe_ptr(), 0), 3)
    assert_equal(libc.recv(fds[1], got.unsafe_ptr(), 8, 0), 3)
    comptime if LINUX:
        # struct mmsghdr: a msghdr of 7 words, then the length as a c_uint.
        assert_equal(libc.sendmmsg(fds[0], msg.unsafe_ptr(), 1, 0), 1)
        assert_equal(msg[7], 3)
        assert_equal(libc.send(fds[0], x.unsafe_ptr(), 2, 0), 2)
        msg[7] = 0
        x[2] = 0
        assert_equal(libc.recvmmsg(fds[1], msg.unsafe_ptr(), 1, 0), 1)
        assert_equal(msg[7], 3)
        assert_equal(x[2], 3)
        var ts: Array[Int64, 2] = [5, 0]
        assert_equal(
            libc.recvmmsg(fds[1], msg.unsafe_ptr(), 1, 0, ts.unsafe_ptr()), 1
        )
        assert_equal(msg[7] & 0xFFFFFFFF, 2)
    _ = x
    _ = iov
    assert_equal(libc.close(fds[0]) + libc.close(fds[1]), 0)


def test_event_descriptors() raises:
    comptime if LINUX:
        var n: Array[UInt64, 1] = [0]
        var e = libc.eventfd(3, 0)
        assert_equal(libc.read(e, n.unsafe_ptr(), 8), 8)
        assert_equal(n[0], 3)
        assert_equal(libc.close(e), 0)
        var t = libc.timerfd_create(1, 0)  # CLOCK_MONOTONIC
        var spec: Array[Int64, 4] = [0, 0, 0, 1_000_000]
        var old: Array[Int64, 4] = [-1, -1, -1, -1]
        assert_equal(libc.timerfd_settime(t, 0, spec.unsafe_ptr()), 0)
        assert_equal(libc.read(t, n.unsafe_ptr(), 8), 8)
        assert_equal(n[0], 1)
        assert_equal(
            libc.timerfd_settime(t, 0, spec.unsafe_ptr(), old.unsafe_ptr()), 0
        )
        assert_equal(old[0], 0)
        assert_equal(libc.close(t), 0)


def test_names() raises:
    var text = String("127.0.0.1")
    var ip = Array[UInt8, 4](fill=0)
    assert_equal(
        libc.inet_pton(AF_INET, text.as_c_string_span(), ip.unsafe_ptr()), 1
    )
    assert_equal(ip[0], 127)
    var out = Array[UInt8, 64](fill=0)
    assert_true(libc.inet_ntop(AF_INET, ip.unsafe_ptr(), out.unsafe_ptr(), 64))
    assert_equal(
        String(
            unsafe_from_utf8=Span(
                unsafe_ptr=out.unsafe_ptr(), length=text.byte_length()
            )
        ),
        text,
    )
    assert_false(libc.inet_ntop(99, ip.unsafe_ptr(), out.unsafe_ptr(), 64))
    # struct addrinfo: four ints first; AI_NUMERICHOST is 4 on both.
    var hints = Array[UInt64, 6](fill=0)
    hints.unsafe_ptr().unsafe_bitcast[c_int]()[] = 4
    var port = String("80")
    for with_service in [False, True]:
        var res: Array[UInt64, 1] = [0]
        var rc: c_int
        if with_service:
            rc = libc.getaddrinfo(
                text.as_c_string_span(),
                port.as_c_string_span().ptr(),
                hints.unsafe_ptr(),
                res.unsafe_ptr(),
            )
        else:
            rc = libc.getaddrinfo(
                text.as_c_string_span(), hints.unsafe_ptr(), res.unsafe_ptr()
            )
        assert_equal(rc, 0)
        assert_true(res[0] != 0)
        libc.freeaddrinfo(
            MutPointer[UInt8, MutUnsafeUntrackedOrigin](
                unsafe_from_address=Int(res[0])
            )
        )
    var bad = String("not an address")
    var none: Array[UInt64, 1] = [0]
    var rc = libc.getaddrinfo(
        bad.as_c_string_span(), hints.unsafe_ptr(), none.unsafe_ptr()
    )
    assert_true(rc != 0)
    assert_true(
        String(CStringSpan(unsafe_from_ptr=libc.gai_strerror(rc))) != ""
    )


def test_readiness() raises:
    var fds: Array[c_int, 2] = [-1, -1]
    assert_equal(libc.socketpair(AF_UNIX, STREAM, 0, fds.unsafe_ptr()), 0)
    var x = [UInt8(1)]
    assert_equal(libc.send(fds[0], x.unsafe_ptr(), 1, 0), 1)
    var ev = Array[UInt64, 8](fill=0)
    comptime if LINUX:
        var ep = libc.epoll_create1(0)
        ev.unsafe_ptr().unsafe_bitcast[UInt32]()[] = 1  # EPOLLIN
        assert_equal(libc.epoll_ctl(ep, 1, fds[1], ev.unsafe_ptr()), 0)
        assert_equal(libc.epoll_wait(ep, ev.unsafe_ptr(), 1, 5000), 1)
        assert_equal(libc.close(ep), 0)
    else:
        var kq = libc.kqueue()
        # struct kevent: ident, filter (EVFILT_READ), flags (EV_ADD), ...
        ev[0] = UInt64(fds[1])
        var half = ev.unsafe_ptr().unsafe_bitcast[Int16]()
        half.unsafe_offset(4)[] = -1
        half.unsafe_offset(5)[] = 1
        var ts: Array[Int64, 2] = [5, 0]
        var change = Optional(ev.unsafe_ptr())
        var out = Array[UInt64, 4](fill=0)
        assert_equal(
            libc.kevent(
                kq,
                change,
                1,
                Optional(out.unsafe_ptr()),
                1,
                Optional(ts.unsafe_ptr()),
            ),
            1,
        )
        assert_equal(out[0], UInt64(fds[1]))
        assert_equal(libc.close(kq), 0)
    assert_equal(libc.close(fds[0]) + libc.close(fds[1]), 0)


def test_memory() raises:
    var page = Int(libc.getpagesize())
    var p = libc.mmap(UInt(page), 3, MAP_ANON_SHARED, -1, 0)
    assert_true(Int(p) != -1, "mmap")
    var b = p.unsafe_bitcast[UInt8]()
    b[] = 5
    assert_equal(libc.msync(p, UInt(page), c_int(4 if LINUX else 0x10)), 0)
    assert_equal(libc.munmap(p, UInt(page)), 0)
    var again = libc.mmap(p, UInt(page), 3, MAP_ANON_SHARED, -1, 0)
    assert_true(Int(again) != -1, "mmap with a hint")
    assert_equal(again.unsafe_bitcast[UInt8]()[], 0)
    _ = p  # only its address was used, as the hint
    assert_equal(libc.munmap(again, UInt(page)), 0)
    assert_equal(Int(libc.mmap(0, 3, MAP_ANON_SHARED, -1, 0)), -1)


def test_time() raises:
    var a = Array[Int64, 2](fill=0)
    var b = Array[Int64, 2](fill=0)
    var clock = c_int(1 if LINUX else 6)  # CLOCK_MONOTONIC
    assert_equal(libc.clock_gettime(clock, a.unsafe_ptr()), 0)
    var ms: Array[Int64, 2] = [0, 1_000_000]
    var left = Array[Int64, 2](fill=0)
    assert_equal(libc.nanosleep(ms.unsafe_ptr()), 0)
    assert_equal(libc.nanosleep(ms.unsafe_ptr(), left.unsafe_ptr()), 0)
    assert_equal(libc.usleep(1000), 0)
    assert_equal(libc.clock_gettime(clock, b.unsafe_ptr()), 0)
    var ns = (b[0] - a[0]) * 1_000_000_000 + b[1] - a[1]
    assert_true(ns >= 3_000_000, String(ns, " ns"))


def _on_term(sig: c_int) abi("C"):
    libc._exit(sig + 50)


def test_processes() raises:
    var parent = libc.getpid()
    var fds: Array[c_int, 2] = [-1, -1]
    assert_equal(libc.pipe(fds.unsafe_ptr()), 0)
    var pid = libc.fork()
    if pid == 0:
        var ok = UInt8(1 if libc.getppid() == parent else 0)
        if libc.signal(15, _on_term) == -1:
            ok = 0
        _ = libc.write(fds[1], Pointer(to=ok), 1)
        for _ in range(100):
            _ = libc.usleep(100_000)
        libc._exit(1)
    var ready = [UInt8(0)]
    assert_equal(libc.read(fds[0], ready.unsafe_ptr(), 1), 1)
    assert_equal(ready[0], 1)
    assert_equal(libc.kill(pid, 15), 0)
    var status: Array[c_int, 1] = [-1]
    assert_equal(libc.waitpid(pid, status.unsafe_ptr(), 0), pid)
    assert_equal(status[0], 65 << 8)  # the handler ran, then exited with 65
    assert_equal(libc.close(fds[0]) + libc.close(fds[1]), 0)


def test_system() raises:
    var name = Array[UInt8, 256](fill=0)
    assert_equal(libc.gethostname(name.unsafe_ptr(), 256), 0)
    assert_true(name[0] != 0)
    assert_true(libc.sysconf(NPROCESSORS) > 0, "processors online")
    assert_equal(
        String(CStringSpan(unsafe_from_ptr=libc.strerror(2))),
        "No such file or directory",
    )
    comptime if not LINUX:
        var size: Array[c_uint, 1] = [256]
        assert_equal(
            libc.ns_get_executable_path(name.unsafe_ptr(), size.unsafe_ptr()), 0
        )
        assert_equal(name[0], 47)  # '/'
        var info = Array[UInt64, 12](fill=0)
        assert_equal(
            libc.proc_pidinfo(libc.getpid(), 4, 0, info.unsafe_ptr(), 96), 96
        )
        assert_true(info[1] > 0, "resident size")


struct Shared:
    var mutex: Array[UInt64, 8]
    var cond: Array[UInt64, 8]
    var count: Int
    var thread: UInt64

    def __init__(out self):
        self.mutex = Array[UInt64, 8](fill=0)
        self.cond = Array[UInt64, 8](fill=0)
        self.count = 0
        self.thread = 0


def _count(arg: libc.ThreadArg) -> libc.ThreadArg:
    ref s = arg.unsafe_bitcast[Shared]()[]
    for _ in range(1000):
        _ = libc.pthread_mutex_lock(s.mutex.unsafe_ptr())
        s.count += 1
        _ = libc.pthread_mutex_unlock(s.mutex.unsafe_ptr())
        _ = libc.sched_yield()
    s.thread = libc.pthread_self()
    _ = libc.pthread_cond_broadcast(s.cond.unsafe_ptr())
    return arg


def test_paths() raises:
    var cwd = Array[UInt8, 4096](fill=0)
    assert_true(libc.getcwd(cwd.unsafe_ptr(), 4096))
    var here = String(
        CStringSpan(unsafe_from_ptr=cwd.unsafe_ptr().unsafe_bitcast[c_char]())
    )
    var name = _path("XXXXXX")
    var room = Array[UInt8, 4096](fill=0)
    for i in range(name.byte_length()):
        room[i] = name.as_bytes()[i]
    var made = room.unsafe_ptr().unsafe_bitcast[c_char]()
    assert_true(libc.mkdtemp(made))
    var dir = String(CStringSpan(unsafe_from_ptr=made))
    assert_false(dir.endswith("XXXXXX"))
    assert_equal(libc.chdir(dir.as_c_string_span()), 0)
    var a = String("a")
    var b = String("b")
    var old = libc.umask(0o077)
    var fd = libc.creat(a.as_c_string_span(), 0o666)
    assert_equal(libc.umask(old), 0o077)
    assert_true(fd >= 0)
    assert_equal(libc.flock(fd, 2 | 4), 0)  # LOCK_EX | LOCK_NB
    assert_equal(libc.close(fd), 0)
    assert_equal(libc.link(a.as_c_string_span(), b.as_c_string_span()), 0)
    # AT_FDCWD, O_RDWR. A process sees the lock of another open file.
    fd = libc.openat(c_int(-100 if LINUX else -2), b.as_c_string_span(), 2)
    assert_true(fd >= 0)
    assert_equal(libc.close(fd), 0)
    assert_equal(libc.access(a.as_c_string_span(), 4), 0)
    assert_equal(libc.chmod(a.as_c_string_span(), 0), 0)
    assert_equal(libc.chmod(a.as_c_string_span(), 0o600), 0)
    var full = Array[UInt8, 4096](fill=0)
    assert_true(libc.realpath(a.as_c_string_span(), full.unsafe_ptr()))
    var none = String("none")
    assert_false(libc.realpath(none.as_c_string_span(), full.unsafe_ptr()))
    assert_equal(libc.readlink(a.as_c_string_span(), full.unsafe_ptr(), 10), -1)
    var fs = Array[UInt64, 280](fill=0)
    assert_equal(libc.statfs(a.as_c_string_span(), fs.unsafe_ptr()), 0)
    # A stream: write through it, then read the file.
    var mode = String("w")
    var hey: Array[UInt8, 3] = [104, 101, 121]
    var f = libc.fopen(a.as_c_string_span(), mode.as_c_string_span())
    assert_true(Bool(f))
    assert_true(libc.fileno(f) > 2)
    assert_equal(libc.fwrite(hey.unsafe_ptr(), 1, 3, f), 3)
    assert_equal(libc.fflush(f), 0)
    assert_equal(libc.fclose(f), 0)
    fd = libc.open(a.as_c_string_span(), 0, 0)
    var got: Array[UInt8, 4] = [0, 0, 0, 0]
    assert_equal(libc.read(fd, got.unsafe_ptr(), 4), 3)
    assert_equal(got[2], 121)
    assert_equal(libc.close(fd), 0)
    mode = "r"
    assert_false(
        Bool(libc.fopen(none.as_c_string_span(), mode.as_c_string_span()))
    )
    comptime if LINUX:
        var fds: Array[c_int, 2] = [-1, -1]
        assert_equal(libc.pipe2(fds.unsafe_ptr(), 0o2000000), 0)
        assert_equal(libc.fcntl(fds[0], 1), 1)  # F_GETFD: FD_CLOEXEC
        assert_equal(libc.close(fds[0]) + libc.close(fds[1]), 0)
    assert_equal(libc.unlink(a.as_c_string_span()), 0)
    assert_equal(libc.unlink(b.as_c_string_span()), 0)
    assert_equal(libc.chdir(here.as_c_string_span()), 0)


def _run(how: Int) raises -> Int:
    """The exit code of `/bin/sh -c 'exit 7'` started one of four ways."""
    var sh = String("/bin/sh")
    var c = String("-c")
    var script = String("test $V = 7 && exit 7")
    var v = String("V=7")
    var argv: Array[UInt64, 4] = [
        UInt64(Int(sh.as_c_string_span().ptr())),
        UInt64(Int(c.as_c_string_span().ptr())),
        UInt64(Int(script.as_c_string_span().ptr())),
        0,
    ]
    var envp: Array[UInt64, 2] = [UInt64(Int(v.as_c_string_span().ptr())), 0]
    var key = String("V")
    var seven = String("7")
    assert_equal(
        libc.setenv(key.as_c_string_span(), seven.as_c_string_span(), 1), 0
    )
    var pid: c_int = 0
    var path = String("/bin/sh")
    if how == 3:
        var attr = Array[UInt64, 64](fill=0)
        var actions = Array[UInt64, 16](fill=0)
        var set = Array[UInt64, 16](fill=0)
        assert_equal(libc.posix_spawnattr_init(attr.unsafe_ptr()), 0)
        assert_equal(
            libc.posix_spawn_file_actions_init(actions.unsafe_ptr()), 0
        )
        assert_equal(
            libc.posix_spawnattr_setsigmask(
                attr.unsafe_ptr(), set.unsafe_ptr()
            ),
            0,
        )
        assert_equal(
            libc.posix_spawnattr_setsigdefault(
                attr.unsafe_ptr(), set.unsafe_ptr()
            ),
            0,
        )
        assert_equal(
            libc.posix_spawnattr_setflags(attr.unsafe_ptr(), 0x04 | 0x08), 0
        )
        comptime if not LINUX:
            assert_equal(
                libc.posix_spawn_file_actions_addinherit_np(
                    actions.unsafe_ptr(), 1
                ),
                0,
            )
        assert_equal(
            libc.posix_spawn(
                Pointer(to=pid),
                path.as_c_string_span(),
                actions.unsafe_ptr(),
                attr.unsafe_ptr(),
                argv.unsafe_ptr(),
                envp.unsafe_ptr(),
            ),
            0,
        )
        assert_equal(
            libc.posix_spawn_file_actions_destroy(actions.unsafe_ptr()), 0
        )
        assert_equal(libc.posix_spawnattr_destroy(attr.unsafe_ptr()), 0)
    else:
        pid = libc.fork()
        if pid == 0:
            _ = libc.setpgid(0, 0)
            _ = libc.setpriority(0, 0, 5)
            if how == 0:
                _ = libc.execv(path.as_c_string_span(), argv.unsafe_ptr())
            elif how == 1:
                _ = libc.execvp(path.as_c_string_span(), argv.unsafe_ptr())
            else:
                _ = libc.execve(
                    path.as_c_string_span(),
                    argv.unsafe_ptr(),
                    envp.unsafe_ptr(),
                )
            libc._exit(1)
    var status: c_int = 0
    var usage = Array[UInt64, 32](fill=0)
    assert_equal(
        libc.wait4(pid, Pointer(to=status), 0, usage.unsafe_ptr()), pid
    )
    assert_true(usage[4] > 0)  # ru_maxrss
    _ = (sh^, c^, script^, v^)
    return Int(status >> 8)


def test_running_programs() raises:
    for how in range(4):
        assert_equal(_run(how), 7)
    var command = String("exit 3")
    assert_equal(libc.system(command.as_c_string_span()) >> 8, 3)


def test_limits_and_signals() raises:
    var usage = Array[UInt64, 32](fill=0)
    assert_equal(libc.getrusage(0, usage.unsafe_ptr()), 0)
    assert_true(usage[4] > 0)
    var nofile = c_int(7 if LINUX else 8)
    var limit: Array[UInt64, 2] = [0, 0]
    assert_equal(libc.getrlimit(nofile, limit.unsafe_ptr()), 0)
    assert_true(limit[0] > 0)
    assert_equal(libc.setrlimit(nofile, limit.unsafe_ptr()), 0)
    # Block SIGUSR1, see it in the old mask, then restore the mask.
    var usr1 = 10 if LINUX else 30
    var set = Array[UInt64, 16](fill=0)
    var old = Array[UInt64, 16](fill=0)
    var was = Array[UInt64, 16](fill=0)
    var setmask = c_int(2 if LINUX else 3)
    set[0] = UInt64(1) << UInt64(usr1 - 1)
    assert_equal(
        libc.sigprocmask(setmask, set.unsafe_ptr(), was.unsafe_ptr()), 0
    )
    assert_equal(
        libc.sigprocmask(setmask, was.unsafe_ptr(), old.unsafe_ptr()), 0
    )
    assert_equal(old[0] & 0xFFFFFFFF, set[0])
    assert_equal(libc.sigprocmask(setmask, was.unsafe_ptr()), 0)
    # SIG_IGN is 1 and the handler is the first word.
    var act = Array[UInt64, 32](fill=0)
    var before = Array[UInt64, 32](fill=0)
    act[0] = 1
    assert_equal(libc.sigaction(c_int(usr1), act.unsafe_ptr()), 0)
    act[0] = 0
    assert_equal(
        libc.sigaction(c_int(usr1), act.unsafe_ptr(), before.unsafe_ptr()), 0
    )
    assert_equal(before[0], 1)


def test_more_system() raises:
    assert_true(libc.time() > 1_700_000_000)
    var malloc = String("malloc")
    assert_true(Bool(libc.dlsym(malloc.as_c_string_span())))
    comptime if LINUX:
        assert_true(libc.getauxval(6) >= 4096)  # AT_PAGESZ
        var getpid_number = c_long(
            39
        ) if CompilationTarget.is_x86() else c_long(172)
        assert_equal(Int(libc.syscall(getpid_number)), Int(libc.getpid()))
        var cpus = Array[UInt64, 16](fill=0)
        assert_equal(
            libc.pthread_getaffinity_np(
                libc.pthread_self(), 128, cpus.unsafe_ptr()
            ),
            0,
        )
        assert_true(cpus[0] != 0)
    else:
        var key = String("hw.pagesize")
        var value: Int = 0
        var size: Int = 8
        assert_equal(
            libc.sysctlbyname(
                key.as_c_string_span(), Pointer(to=value), Pointer(to=size)
            ),
            0,
        )
        assert_equal(value, Int(libc.getpagesize()))
    var list: UInt64 = 0
    assert_equal(libc.getifaddrs(Pointer(to=list)), 0)
    assert_true(list != 0)
    libc.freeifaddrs(
        MutPointer[UInt8, MutUnsafeUntrackedOrigin](
            unsafe_from_address=Int(list)
        )
    )
    var attr = Array[UInt64, 8](fill=0)
    var stack: Int = 0
    assert_equal(libc.pthread_attr_init(attr.unsafe_ptr()), 0)
    assert_equal(libc.pthread_attr_setstacksize(attr.unsafe_ptr(), 1 << 20), 0)
    assert_equal(
        libc.pthread_attr_getstacksize(attr.unsafe_ptr(), Pointer(to=stack)), 0
    )
    assert_equal(stack, 1 << 20)
    assert_equal(libc.pthread_attr_destroy(attr.unsafe_ptr()), 0)


def test_environment() raises:
    var name = String("LIBC_MOJO_TEST")
    var value = String("seven")
    assert_false(Bool(libc.getenv(name.as_c_string_span())), "not set yet")
    assert_equal(
        libc.setenv(name.as_c_string_span(), value.as_c_string_span(), 1), 0
    )
    guard case .some(got) = libc.getenv(name.as_c_string_span()) else:
        raise Error("getenv found nothing")
    assert_equal(String(unsafe_from_utf8_ptr=got), value)


def test_terminal() raises:
    # `c_lflag` is the fourth field: 4 bytes each on Linux, 8 on macOS.
    comptime LFLAG = 12 if LINUX else 24
    comptime ECHO = UInt8(8)
    var ptmx = String("/dev/ptmx")
    var fd = libc.open(ptmx.as_c_string_span(), c_int(2), c_int(0))
    assert_true(fd >= 0, "open /dev/ptmx")
    var terminal = fd
    comptime if not LINUX:
        # macOS has no settings to read until the other side is open. These are
        # grantpt, unlockpt and ptsname: TIOCPTYGRANT, UNLK and GNAME.
        var name = Array[UInt8, 128](fill=0)
        assert_equal(libc.ioctl(fd, c_ulong(0x20007454)), 0)
        assert_equal(libc.ioctl(fd, c_ulong(0x20007452)), 0)
        assert_equal(libc.ioctl(fd, c_ulong(0x40807453), name.unsafe_ptr()), 0)
        var path = String(unsafe_from_utf8_ptr=name.unsafe_ptr())
        terminal = libc.open(path.as_c_string_span(), c_int(2), c_int(0))
        assert_true(terminal >= 0, "open the terminal")
    var before = Array[UInt8, 72](fill=0)
    assert_equal(libc.tcgetattr(terminal, before.unsafe_ptr()), 0)
    var changed = before.copy()
    changed[LFLAG] ^= ECHO
    assert_equal(libc.tcsetattr(terminal, 0, changed.unsafe_ptr()), 0)
    var after = Array[UInt8, 72](fill=0)
    assert_equal(libc.tcgetattr(terminal, after.unsafe_ptr()), 0)
    assert_equal(after[LFLAG], before[LFLAG] ^ ECHO)
    assert_equal(libc.close(terminal), 0)
    comptime if not LINUX:
        assert_equal(libc.close(fd), 0)
    # Closed, so not a terminal.
    assert_equal(libc.tcgetattr(terminal, after.unsafe_ptr()), -1)
    assert_equal(libc.tcsetattr(terminal, 0, before.unsafe_ptr()), -1)


def test_the_rest() raises:
    var text = String("2.5e3x")
    assert_equal(libc.strtod(text.as_c_string_span()), 2500)
    var end: Int = 0
    var c_text = text.as_c_string_span()
    assert_equal(libc.strtod(c_text, Pointer(to=end)), 2500)
    assert_equal(end - Int(c_text.ptr()), 5)
    assert_equal(libc.alarm(100), 0)
    assert_true(libc.alarm(0) > 90)
    assert_equal(Int(libc.getuid()), std_getuid())
    var link = _path("symlink")
    assert_equal(
        libc.symlink(text.as_c_string_span(), link.as_c_string_span()), 0
    )
    var target = Array[UInt8, 64](fill=0)
    assert_equal(
        libc.readlink(link.as_c_string_span(), target.unsafe_ptr(), 64), 6
    )
    assert_equal(target[4], 51)  # "3"
    assert_equal(libc.unlink(link.as_c_string_span()), 0)
    comptime if LINUX:
        var cpus = Array[UInt64, 16](fill=0)
        assert_true(libc.sched_getaffinity(0, 128, cpus.unsafe_ptr()) >= 0)
        assert_true(cpus[0] != 0)
        assert_equal(libc.sched_setaffinity(0, 128, cpus.unsafe_ptr()), 0)
    else:
        assert_true(libc.ns_get_environ()[] != 0)
        # PROC_PPID_ONLY, the children of this process's parent.
        var pids = Array[c_int, 4096](fill=0)
        assert_true(
            libc.proc_listpids(
                6, c_uint(libc.getppid()), pids.unsafe_ptr(), 4096 * 4
            )
            > 0
        )
        var host = libc.mach_host_self()
        var processors: c_uint = 0
        var info: UInt = 0
        var count: c_uint = 0
        # PROCESSOR_CPU_LOAD_INFO: four numbers for each core.
        assert_equal(
            libc.host_processor_info(
                host,
                2,
                Pointer(to=processors),
                Pointer(to=info),
                Pointer(to=count),
            ),
            0,
        )
        assert_equal(count, processors * 4)
        assert_equal(
            libc.vm_deallocate(libc.task_self_trap(), info, UInt(count) * 4),
            0,
        )
        var stats = Array[UInt64, 32](fill=0)
        count = 38  # HOST_VM_INFO64_COUNT
        assert_equal(
            libc.host_statistics64(
                host, 4, stats.unsafe_ptr(), Pointer(to=count)
            ),
            0,
        )
        assert_true(stats[0] > 0)


def test_threads() raises:
    var s = Shared()
    var arg = libc.ThreadArg(unsafe_from_address=Int(Pointer(to=s)))
    var m = s.mutex.unsafe_ptr()
    var c = s.cond.unsafe_ptr()
    assert_equal(libc.pthread_mutex_init(m), 0)
    assert_equal(libc.pthread_cond_init(c), 0)
    var attr = Array[UInt64, 8](fill=0)
    assert_equal(libc.pthread_attr_init(attr.unsafe_ptr()), 0)
    assert_equal(libc.pthread_attr_setstacksize(attr.unsafe_ptr(), 1 << 20), 0)
    var a: UInt64 = 0
    var b: UInt64 = 0
    assert_equal(libc.pthread_create(Pointer(to=a), _count, arg), 0)
    assert_equal(
        libc.pthread_create(Pointer(to=b), attr.unsafe_ptr(), _count, arg), 0
    )
    assert_equal(libc.pthread_attr_destroy(attr.unsafe_ptr()), 0)
    var result: Array[UInt64, 1] = [0]
    assert_equal(libc.pthread_join(a, result.unsafe_ptr()), 0)
    assert_equal(Int(result[0]), Int(arg))
    assert_equal(libc.pthread_join(b), 0)
    assert_equal(s.count, 2000)
    assert_true(s.thread == a or s.thread == b)

    # A wait that times out, holding the mutex again afterwards.
    var until = Array[Int64, 2](fill=0)
    assert_equal(libc.clock_gettime(0, until.unsafe_ptr()), 0)
    assert_equal(libc.pthread_mutex_lock(m), 0)
    assert_equal(
        libc.pthread_cond_timedwait(c, m, until.unsafe_ptr()),
        ETIMEDOUT,
    )
    assert_true(libc.pthread_mutex_trylock(m) != 0)

    # A wait that a third thread's broadcast ends.
    assert_equal(libc.pthread_create(Pointer(to=a), _count, arg), 0)
    while s.count < 3000:
        assert_equal(libc.pthread_cond_wait(c, m), 0)
    assert_equal(libc.pthread_mutex_unlock(m), 0)
    assert_equal(libc.pthread_detach(a), 0)
    # Detached, so there is no join to say it has let go of `s`.
    _ = libc.usleep(100_000)
    assert_equal(libc.pthread_cond_signal(c), 0)
    comptime if LINUX:
        var cpus = Array[UInt64, 16](fill=~0)
        assert_equal(
            libc.pthread_setaffinity_np(
                libc.pthread_self(), 128, cpus.unsafe_ptr()
            ),
            0,
        )
    assert_equal(libc.pthread_cond_destroy(c), 0)
    assert_equal(libc.pthread_mutex_destroy(m), 0)
    _ = s^


def main() raises:
    TestSuite.discover_tests[__functions_in_module()]().run()
