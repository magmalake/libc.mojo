"""C library functions, each declared once.

Mojo accepts one signature per C symbol in a program. Two libraries that both
declare `send`, one passing the buffer as a pointer and the other as an `Int`
address, can't be used together: the build stops with "existing function with
conflicting signature". Libraries that call these functions instead share one
declaration, so they can.

The functions are thin: the C arguments and the C return value, no error
handling and no retries. Buffers are pointers to any type.

How each declaration was chosen:

1. If Mojo's standard library declares the function, the same way it does.
   `tests/test_std.mojo` builds a program that uses both.
2. Otherwise the C header: an address is a pointer, never an `Int`; one that
   callers pass as NULL is an `Optional`; and a variadic function says so.

A released declaration never changes. New ones are only added, so a package
can depend on a range of versions.
"""

from .event import (
    epoll_create1,
    epoll_ctl,
    epoll_wait,
    eventfd,
    kevent,
    kqueue,
    timerfd_create,
    timerfd_settime,
)
from .file import (
    access,
    chdir,
    chmod,
    close,
    creat,
    dup,
    dup2,
    fcntl,
    flock,
    ftruncate,
    getcwd,
    ioctl,
    isatty,
    link,
    mkdtemp,
    open,
    openat,
    pipe,
    pipe2,
    read,
    readlink,
    realpath,
    rename,
    statfs,
    statvfs,
    symlink,
    umask,
    unlink,
    utimes,
    write,
)
from .mach import (
    host_processor_info,
    host_statistics64,
    mach_host_self,
    task_self_trap,
    vm_deallocate,
)
from .memory import (
    getpagesize,
    mmap,
    msync,
    munmap,
)
from .netdb import (
    freeaddrinfo,
    freeifaddrs,
    gai_strerror,
    getaddrinfo,
    getifaddrs,
    inet_ntop,
    inet_pton,
)
from .process import (
    _exit,
    alarm,
    dlsym,
    execv,
    execve,
    execvp,
    fork,
    getauxval,
    getenv,
    gethostname,
    getpid,
    getppid,
    getrlimit,
    getrusage,
    getuid,
    kill,
    ns_get_environ,
    ns_get_executable_path,
    proc_listpids,
    proc_pidinfo,
    sched_getaffinity,
    sched_setaffinity,
    setenv,
    setpgid,
    setpriority,
    setrlimit,
    sigaction,
    signal,
    sigprocmask,
    strerror,
    strtod,
    syscall,
    sysconf,
    sysctlbyname,
    system,
    wait4,
    waitpid,
)
from .pthread import (
    StartRoutine,
    ThreadArg,
    pthread_attr_destroy,
    pthread_attr_getstacksize,
    pthread_attr_init,
    pthread_attr_setstacksize,
    pthread_cond_broadcast,
    pthread_cond_destroy,
    pthread_cond_init,
    pthread_cond_signal,
    pthread_cond_timedwait,
    pthread_cond_wait,
    pthread_create,
    pthread_detach,
    pthread_getaffinity_np,
    pthread_join,
    pthread_mutex_destroy,
    pthread_mutex_init,
    pthread_mutex_lock,
    pthread_mutex_trylock,
    pthread_mutex_unlock,
    pthread_self,
    pthread_setaffinity_np,
    sched_yield,
)
from .socket import (
    accept,
    accept4,
    bind,
    connect,
    getpeername,
    getsockname,
    getsockopt,
    listen,
    poll,
    recv,
    recvfrom,
    recvmmsg,
    send,
    sendmmsg,
    sendmsg,
    sendto,
    setsockopt,
    shutdown,
    socket,
    socketpair,
    writev,
)
from .spawn import (
    posix_spawn,
    posix_spawn_file_actions_addinherit_np,
    posix_spawn_file_actions_destroy,
    posix_spawn_file_actions_init,
    posix_spawnattr_destroy,
    posix_spawnattr_init,
    posix_spawnattr_setflags,
    posix_spawnattr_setsigdefault,
    posix_spawnattr_setsigmask,
)
from .stdio import (
    FilePtr,
    fclose,
    fflush,
    fileno,
    fopen,
    fwrite,
)
from .termios import tcgetattr, tcsetattr
from .time import (
    clock_gettime,
    nanosleep,
    time,
    usleep,
)
from .types import nfds_t, off_t, pthread_t, socklen_t
