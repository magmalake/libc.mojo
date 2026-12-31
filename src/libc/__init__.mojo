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

A released declaration never changes, and stays in the module it was released
in. New ones are only added, so a package can depend on a range of versions: a
compiled package refers to a function by its module, and the compiler crashes if
it isn't defined there (`tests/layout.sh`).
"""

from .dirent import (
    DirPtr,
    closedir,
    opendir,
    readdir,
)
from .dlfcn import (
    dladdr,
)
from .errno import (
    errno_location,
)
from .event import (
    epoll_create1,
    epoll_ctl,
    epoll_wait,
    eventfd,
    eventfd_write,
    kevent,
    kevent64,
    kqueue,
    signalfd,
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
    fstat,
    fsync,
    ftruncate,
    getcwd,
    ioctl,
    isatty,
    link,
    lseek,
    lstat,
    mkdir,
    mkdtemp,
    open,
    openat,
    pipe,
    pipe2,
    pread,
    pwrite,
    read,
    readlink,
    realpath,
    rename,
    rmdir,
    stat,
    statfs,
    statvfs,
    symlink,
    umask,
    unlink,
    unlinkat,
    utimes,
    write,
)
from .mach import (
    host_processor_info,
    host_statistics64,
    mach_absolute_time,
    mach_host_self,
    mach_timebase_info,
    task_self_trap,
    task_set_exception_ports,
    vm_deallocate,
)
from .math import (
    exp,
    fmod,
    pow,
)
from .memory import (
    getpagesize,
    madvise,
    mmap,
    mprotect,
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
    gethostname,
    getpid,
    getppid,
    getrlimit,
    getrusage,
    getuid,
    kill,
    ns_get_environ,
    ns_get_executable_path,
    prctl,
    proc_listpids,
    proc_pidinfo,
    raise_,
    sched_getaffinity,
    sched_setaffinity,
    setenv,
    setpgid,
    setpriority,
    setrlimit,
    sigaction,
    sigaltstack,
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
    KeyDestructor,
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
    pthread_getspecific,
    pthread_join,
    pthread_key_create,
    pthread_key_delete,
    pthread_kill,
    pthread_mutex_destroy,
    pthread_mutex_init,
    pthread_mutex_lock,
    pthread_mutex_trylock,
    pthread_mutex_unlock,
    pthread_self,
    pthread_set_qos_class_self_np,
    pthread_setaffinity_np,
    pthread_setspecific,
    pthread_sigmask,
    sched_yield,
)
from .random import (
    arc4random_buf,
    getentropy,
    getrandom,
)
from .semaphore import (
    SemPtr,
    sem_close,
    sem_open,
    sem_post,
    sem_trywait,
    sem_unlink,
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
    readv,
    recv,
    recvfrom,
    recvmmsg,
    recvmsg,
    send,
    sendfile,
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
    posix_spawn_file_actions_addchdir_np,
    posix_spawn_file_actions_addclose,
    posix_spawn_file_actions_adddup2,
    posix_spawn_file_actions_addinherit_np,
    posix_spawn_file_actions_addopen,
    posix_spawn_file_actions_destroy,
    posix_spawn_file_actions_init,
    posix_spawnattr_destroy,
    posix_spawnattr_init,
    posix_spawnattr_setflags,
    posix_spawnattr_setsigdefault,
    posix_spawnattr_setsigmask,
    posix_spawnp,
)
from .stdio import (
    FilePtr,
    fclose,
    feof,
    fflush,
    fgetc,
    fileno,
    fopen,
    fread,
    fseek,
    ftell,
    fwrite,
    getchar,
)
from .stdlib import (
    aligned_alloc,
    calloc,
    exit,
    free,
    getenv,
    malloc,
)
from .string import (
    memcmp,
    memcpy,
    memmove,
    memset,
    strlen,
)
from .system import (
    uname,
)
from .termios import (
    tcgetattr,
    tcsetattr,
)
from .time import (
    clock_gettime,
    clock_gettime_nsec_np,
    nanosleep,
    setitimer,
    time,
    usleep,
)
from .types import (
    nfds_t,
    off_t,
    pthread_key_t,
    pthread_t,
    socklen_t,
)
