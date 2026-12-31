"""Calls every function once and checks what it did."""

import libc
from libc import process
from libc.pthread import sched_yield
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


def test_bytes() raises:
    guard case .some(a) = libc.malloc(16) else:
        raise Error("malloc")
    guard case .some(b) = libc.calloc(4, 4) else:
        raise Error("calloc")
    guard case .some(c) = libc.aligned_alloc(64, 128) else:
        raise Error("aligned_alloc")
    assert_equal(Int(c) % 64, 0)
    assert_equal(Int(libc.memset(a, 7, 16)), Int(a))
    assert_true(libc.memcmp(a, b, 16) > 0)
    assert_equal(Int(libc.memcpy(b, a, 16)), Int(b))
    assert_equal(libc.memcmp(a, b, 16), 0)
    libc.free(a)
    libc.free(b)
    libc.free(c)
    var bytes = [UInt8(1), UInt8(2), UInt8(3), UInt8(4)]
    var p = bytes.unsafe_ptr()
    var src = p.unsafe_origin_cast[MutUnsafeUntrackedOrigin]()
    _ = libc.memmove(p.unsafe_offset(1), src, 3)
    assert_equal(bytes[1], 1)
    assert_equal(bytes[3], 3)
    var text = String("hello")
    assert_equal(libc.strlen(text.as_c_string_span()), 5)


def test_numbers() raises:
    assert_equal(libc.exp(0), 1)
    assert_equal(libc.pow(2, 10), 1024)
    assert_equal(libc.fmod(7, 4), 3)
    var a = Array[UInt64, 4](fill=0)
    assert_equal(libc.getentropy(a.unsafe_ptr(), 32), 0)
    assert_true(a[0] != 0 and a[3] != 0)
    comptime if LINUX:
        assert_equal(libc.getrandom(a.unsafe_ptr(), 32, 0), 32)
    else:
        var before = a[3]
        libc.arc4random_buf(a.unsafe_ptr(), 32)
        assert_true(a[3] != before)


def test_directories() raises:
    var dir = _path("dir")
    var inside = String(dir, "/inside")
    var d = dir.as_c_string_span()
    assert_equal(libc.mkdir(d, 0o700), 0)
    assert_equal(libc.mkdir(d, 0o700), -1)
    assert_equal(libc.errno_location()[], 17)  # EEXIST
    var fd = libc.open(inside.as_c_string_span(), O_CREAT_RDWR, c_int(0o600))
    assert_true(fd >= 0)
    var data = [UInt8(1), UInt8(2), UInt8(3), UInt8(4)]
    assert_equal(libc.pwrite(fd, data.unsafe_ptr(), 4, 6), 4)
    var back = Array[UInt8, 4](fill=0)
    assert_equal(libc.pread(fd, back.unsafe_ptr(), 4, 8), 2)
    assert_equal(back[0], 3)
    assert_equal(libc.lseek(fd, 0, 2), 10)
    assert_equal(libc.lseek(fd, 6, 0), 6)
    # Two buffers, 1 byte and 3.
    var iov: Array[Int, 4] = [
        Int(back.unsafe_ptr()),
        1,
        Int(back.unsafe_ptr()) + 1,
        3,
    ]
    assert_equal(libc.readv(fd, iov.unsafe_ptr(), 2), 4)
    assert_equal(back[3], 4)
    assert_equal(libc.fsync(fd), 0)
    # `st_size` is at byte 48 on Linux and 96 on macOS.
    comptime SIZE = 6 if LINUX else 12
    var st = Array[UInt64, 18](fill=0)
    assert_equal(libc.fstat(fd, st.unsafe_ptr()), 0)
    assert_equal(st[SIZE], 10)
    st[SIZE] = 0
    assert_equal(libc.stat(inside.as_c_string_span(), st.unsafe_ptr()), 0)
    assert_equal(st[SIZE], 10)
    st[SIZE] = 0
    assert_equal(libc.lstat(inside.as_c_string_span(), st.unsafe_ptr()), 0)
    assert_equal(st[SIZE], 10)
    assert_equal(libc.close(fd), 0)

    guard case .some(handle) = libc.opendir(d) else:
        raise Error("opendir")
    var found = 0
    while case .some(entry) = libc.readdir(handle):
        var name = entry.unsafe_bitcast[UInt8]().unsafe_offset(
            19 if LINUX else 21
        )
        if String(unsafe_from_utf8_ptr=name) == "inside":
            found += 1
    assert_equal(found, 1)
    assert_equal(libc.closedir(handle), 0)

    var at = libc.open(d, c_int(0))
    var name = String("inside")
    assert_equal(libc.unlinkat(at, name.as_c_string_span(), 0), 0)
    assert_equal(libc.close(at), 0)
    assert_equal(libc.rmdir(d), 0)
    assert_equal(libc.rmdir(d), -1)


def test_streams() raises:
    var path = _path("stream")
    var mode = String("w+")
    var f = libc.fopen(path.as_c_string_span(), mode.as_c_string_span())
    assert_true(Bool(f))
    var data = [UInt8(65), UInt8(66), UInt8(67)]
    assert_equal(libc.fwrite(data.unsafe_ptr(), 1, 3, f), 3)
    assert_equal(libc.ftell(f), 3)
    assert_equal(libc.fseek(f, 1, 0), 0)
    assert_equal(libc.fgetc(f), 66)
    var back = Array[UInt8, 4](fill=0)
    assert_equal(libc.feof(f), 0)
    assert_equal(libc.fread(back.unsafe_ptr(), 1, 4, f), 1)
    assert_equal(back[0], 67)
    assert_true(libc.feof(f) != 0)
    assert_equal(libc.fgetc(f), -1)
    assert_equal(libc.fclose(f), 0)
    # Standard input, from the file.
    var was = libc.dup(0)
    var fd = libc.open(path.as_c_string_span(), c_int(0))
    assert_equal(libc.dup2(fd, 0), 0)
    assert_equal(libc.getchar(), 65)
    assert_equal(libc.dup2(was, 0), 0)
    assert_equal(libc.close(was) + libc.close(fd), 0)
    assert_equal(libc.unlink(path.as_c_string_span()), 0)


def test_messages() raises:
    var pair = Array[c_int, 2](fill=0)
    assert_equal(libc.socketpair(AF_UNIX, STREAM, 0, pair.unsafe_ptr()), 0)
    var data = [UInt8(1), UInt8(2), UInt8(3)]
    assert_equal(libc.send(pair[0], data.unsafe_ptr(), 3, 0), 3)
    var back = Array[UInt8, 8](fill=0)
    var iov: Array[Int, 2] = [Int(back.unsafe_ptr()), 8]
    # `msg_iov` and its count are the third and fourth words.
    var msg = Array[Int, 7](fill=0)
    msg[2] = Int(iov.unsafe_ptr())
    msg[3] = 1
    assert_equal(libc.recvmsg(pair[1], msg.unsafe_ptr(), 0), 3)
    assert_equal(back[2], 3)
    _ = iov

    var path = _path("sent")
    var file = libc.open(path.as_c_string_span(), O_CREAT_RDWR, c_int(0o600))
    assert_equal(libc.write(file, data.unsafe_ptr(), 3), 3)
    var length: Int64 = 0
    comptime if LINUX:
        assert_equal(libc.lseek(file, 0, 0), 0)
        assert_equal(libc.sendfile(pair[0], file, 1), 1)
        length = 1
        assert_equal(libc.sendfile(pair[0], file, Pointer(to=length), 8), 2)
        assert_equal(length, 3)
        assert_equal(libc.recv(pair[1], back.unsafe_ptr(), 8, 0), 3)
    else:
        assert_equal(libc.sendfile(file, pair[0], 1, Pointer(to=length), 0), 0)
        assert_equal(length, 2)
        assert_equal(libc.recv(pair[1], back.unsafe_ptr(), 8, 0), 2)
        assert_equal(back[0], 2)
    assert_equal(libc.close(file), 0)
    assert_equal(libc.unlink(path.as_c_string_span()), 0)
    assert_equal(libc.close(pair[0]) + libc.close(pair[1]), 0)


def test_system_details() raises:
    var name = Array[UInt8, 1280](fill=0)
    assert_equal(libc.uname(name.unsafe_ptr()), 0)
    assert_equal(
        String(unsafe_from_utf8_ptr=name.unsafe_ptr()),
        "Linux" if LINUX else "Darwin",
    )
    var symbol = String("malloc")
    guard case .some(address) = libc.dlsym(symbol.as_c_string_span()) else:
        raise Error("dlsym")
    var info = Array[Int, 4](fill=0)
    assert_true(libc.dladdr(address, info.unsafe_ptr()) != 0)
    assert_true(info[0] != 0)

    var page = Int(libc.getpagesize())
    var map = libc.mmap(UInt(page), 3, MAP_ANON_SHARED, -1, 0)
    assert_true(Int(map) != -1)
    assert_equal(libc.madvise(map, UInt(page), 3), 0)  # MADV_WILLNEED
    assert_equal(libc.mprotect(map, UInt(page), 1), 0)
    assert_equal(libc.munmap(map, UInt(page)), 0)

    comptime if LINUX:
        assert_equal(libc.prctl(3), 1)  # PR_GET_DUMPABLE
        assert_equal(libc.prctl(4, c_ulong(1)), 0)
    else:
        var ratio = Array[c_uint, 2](fill=0)
        assert_equal(libc.mach_timebase_info(ratio.unsafe_ptr()), 0)
        assert_true(ratio[0] > 0 and ratio[1] > 0)
        var ticks = libc.mach_absolute_time()
        assert_true(libc.mach_absolute_time() >= ticks)
        assert_true(libc.clock_gettime_nsec_np(6) > 0)  # CLOCK_MONOTONIC
        # No port for no exceptions: EXCEPTION_DEFAULT, THREAD_STATE_NONE.
        assert_equal(
            libc.task_set_exception_ports(libc.task_self_trap(), 0, 0, 1, 5), 0
        )
        # QOS_CLASS_DEFAULT.
        assert_equal(libc.pthread_set_qos_class_self_np(0x15, 0), 0)


def test_semaphores() raises:
    var name = String("/libc-mojo-", libc.getpid())
    var n = name.as_c_string_span()
    var O_CREAT = c_int(0o100 if LINUX else 0x200)
    var sem = libc.sem_open(n, O_CREAT, c_int(0o600), c_int(1))
    guard case .some(address) = sem else:
        raise Error("sem_open")
    assert_true(Int(address) != -1, "sem_open")
    assert_equal(libc.sem_trywait(sem), 0)
    assert_equal(libc.sem_trywait(sem), -1)
    assert_equal(libc.sem_post(sem), 0)
    assert_equal(libc.sem_trywait(sem), 0)
    assert_equal(libc.sem_close(sem), 0)
    assert_equal(libc.sem_unlink(n), 0)
    assert_equal(libc.sem_unlink(n), -1)


def _clear(value: libc.ThreadArg):
    value[] = 0


def _set_key(arg: libc.ThreadArg) -> libc.ThreadArg:
    """`arg` is a key, then the byte that its destructor clears."""
    var key = arg.unsafe_bitcast[libc.pthread_key_t]()[]
    _ = libc.pthread_setspecific(key, arg.unsafe_offset(8))
    return arg


def test_thread_keys_and_signals() raises:
    var key: libc.pthread_key_t = 0
    assert_equal(libc.pthread_key_create(Pointer(to=key)), 0)
    assert_false(Bool(libc.pthread_getspecific(key)))
    var byte: UInt8 = 7
    var p = libc.ThreadArg(unsafe_from_address=Int(Pointer(to=byte)))
    assert_equal(libc.pthread_setspecific(key, p), 0)
    guard case .some(got) = libc.pthread_getspecific(key) else:
        raise Error("pthread_getspecific")
    assert_equal(got[], 7)
    _ = byte
    assert_equal(libc.pthread_key_delete(key), 0)

    # A thread's destructor clears the byte after the key.
    var room: Array[UInt64, 2] = [0, 9]
    var arg = libc.ThreadArg(unsafe_from_address=Int(room.unsafe_ptr()))
    var second = arg.unsafe_bitcast[libc.pthread_key_t]()
    assert_equal(libc.pthread_key_create(second, _clear), 0)
    var thread: libc.pthread_t = 0
    assert_equal(libc.pthread_create(Pointer(to=thread), _set_key, arg), 0)
    assert_equal(libc.pthread_join(thread), 0)
    assert_equal(arg.unsafe_offset(8)[], 0)
    assert_equal(libc.pthread_key_delete(second[]), 0)
    _ = room

    # Signal 0 only checks that the thread is there.
    assert_equal(libc.pthread_kill(libc.pthread_self(), 0), 0)
    assert_equal(libc.raise_(0), 0)
    var usr1 = c_int(10 if LINUX else 30)
    var set = Array[UInt64, 16](fill=0)
    set[0] = UInt64(1) << UInt64(usr1 - 1)
    var old = Array[UInt64, 16](fill=0)
    var block = c_int(0 if LINUX else 1)
    var unblock = c_int(1 if LINUX else 2)
    assert_equal(libc.pthread_sigmask(block, set.unsafe_ptr()), 0)
    comptime if LINUX:
        # Blocked, so it waits to be read.
        var fd = libc.signalfd(-1, set.unsafe_ptr(), 0)
        assert_true(fd >= 0)
        assert_equal(libc.raise_(usr1), 0)
        var signal = Array[c_uint, 32](fill=0)
        assert_equal(libc.read(fd, signal.unsafe_ptr(), 128), 128)
        assert_equal(signal[0], c_uint(usr1))
        assert_equal(libc.close(fd), 0)
        var event = libc.eventfd(0, 0)
        assert_equal(libc.eventfd_write(event, 5), 0)
        var count: UInt64 = 0
        assert_equal(libc.read(event, Pointer(to=count), 8), 8)
        assert_equal(count, 5)
        assert_equal(libc.close(event), 0)
    else:
        # EVFILT_USER, added and triggered, on a 48-byte event.
        var kq = libc.kqueue()
        var event = Array[UInt64, 6](fill=0)
        event[0] = 1
        event[1] = 0xFFF6 | 0x1 << 16 | 0x01000000 << 32
        var out = Array[UInt64, 6](fill=0)
        assert_equal(
            libc.kevent64(
                kq,
                Optional(event.unsafe_ptr()),
                1,
                Optional(out.unsafe_ptr()),
                1,
                0,
                Optional[ImmPointer[UInt8, ImmUnsafeUntrackedOrigin]](None),
            ),
            1,
        )
        assert_equal(out[0], 1)
        assert_equal(libc.close(kq), 0)
    assert_equal(
        libc.pthread_sigmask(unblock, set.unsafe_ptr(), old.unsafe_ptr()), 0
    )
    assert_equal(old[0] & 0xFFFFFFFF, set[0])

    # A timer far away, then none. `it_value`'s seconds are the third word.
    var timer: Array[Int64, 4] = [0, 0, 100, 0]
    assert_equal(libc.setitimer(0, timer.unsafe_ptr()), 0)
    timer[2] = 0
    var before = Array[Int64, 4](fill=0)
    assert_equal(libc.setitimer(0, timer.unsafe_ptr(), before.unsafe_ptr()), 0)
    assert_true(before[2] > 90)

    # A signal stack: the address, then its size and flags in either order.
    comptime BYTES = 65536
    var memory = List[UInt8](length=BYTES, fill=0)
    var stack = Array[Int, 3](fill=0)
    stack[0] = Int(memory.unsafe_ptr())
    stack[2 if LINUX else 1] = BYTES
    var was = Array[Int, 3](fill=0)
    assert_equal(libc.sigaltstack(stack.unsafe_ptr(), was.unsafe_ptr()), 0)
    # Back to what the runtime had.
    assert_equal(libc.sigaltstack(was.unsafe_ptr()), 0)
    _ = memory^


def test_spawning_on_path() raises:
    var out = _path("spawned")
    var dir = String("/")
    var shell = String("sh")
    var flag = String("-c")
    var script = String("pwd; echo err >&2")
    var argv: Array[Int, 4] = [
        Int(shell.as_c_string_span().ptr()),
        Int(flag.as_c_string_span().ptr()),
        Int(script.as_c_string_span().ptr()),
        0,
    ]
    var envp = Array[Int, 1](fill=0)
    var attr = Array[UInt64, 42](fill=0)
    var actions = Array[UInt64, 10](fill=0)
    var a = actions.unsafe_ptr()
    assert_equal(libc.posix_spawnattr_init(attr.unsafe_ptr()), 0)
    assert_equal(libc.posix_spawn_file_actions_init(a), 0)
    assert_equal(
        libc.posix_spawn_file_actions_addopen(
            a, 1, out.as_c_string_span(), O_CREAT_RDWR, 0o600
        ),
        0,
    )
    assert_equal(libc.posix_spawn_file_actions_adddup2(a, 1, 2), 0)
    assert_equal(libc.posix_spawn_file_actions_addclose(a, 0), 0)
    assert_equal(
        libc.posix_spawn_file_actions_addchdir_np(a, dir.as_c_string_span()), 0
    )
    var pid: c_int = 0
    assert_equal(
        libc.posix_spawnp(
            Pointer(to=pid),
            shell.as_c_string_span(),
            a,
            attr.unsafe_ptr(),
            argv.unsafe_ptr(),
            envp.unsafe_ptr(),
        ),
        0,
    )
    _ = (shell, flag, script)
    var status: c_int = -1
    assert_equal(libc.waitpid(pid, Pointer(to=status), 0), pid)
    assert_equal(status, 0)
    assert_equal(libc.posix_spawn_file_actions_destroy(a), 0)
    assert_equal(libc.posix_spawnattr_destroy(attr.unsafe_ptr()), 0)
    with open(out, "r") as f:
        assert_equal(f.read(), "/\nerr\n")
    assert_equal(libc.unlink(out.as_c_string_span()), 0)

    # `exit`, in a child.
    var child = libc.fork()
    if child == 0:
        libc.exit(3)
    assert_equal(libc.waitpid(child, Pointer(to=status), 0), child)
    assert_equal(status >> 8, 3)


def test_old_module_paths() raises:
    """Paths that worked in 0.1.3."""
    var text = String("2.5")
    var name = String("LIBC_MOJO_OLD")
    var t = text.as_c_string_span()
    var n = name.as_c_string_span()
    assert_equal(sched_yield(), 0)
    assert_equal(process.strtod(t), 2.5)
    assert_equal(process.setenv(n, t, 1), 0)
    assert_equal(process.system(t) >> 8, 127)
    assert_true(process.sysconf(NPROCESSORS) > 0)
    assert_true(process.strerror(2)[] != 0)
    assert_false(Bool(process.dlsym(n)))
    var host = Array[UInt8, 256](fill=0)
    assert_equal(process.gethostname(host.unsafe_ptr(), 256), 0)
    comptime if LINUX:
        assert_true(process.getauxval(6) >= 4096)
        var cpus = Array[UInt64, 16](fill=0)
        assert_true(process.sched_getaffinity(0, 128, cpus.unsafe_ptr()) >= 0)
        assert_equal(process.sched_setaffinity(0, 128, cpus.unsafe_ptr()), 0)
    else:
        var key = String("hw.pagesize")
        var value: Int = 0
        var size: Int = 8
        assert_equal(
            process.sysctlbyname(
                key.as_c_string_span(), Pointer(to=value), Pointer(to=size)
            ),
            0,
        )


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
