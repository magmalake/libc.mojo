# Changelog

## 0.1.5 - 2026-12-31

- Fixed the compiler crashing on packages built with 0.1.3, such as evloop.
  0.1.4 moved 12 functions to other modules, and a compiled package looks for a
  function in the module it was built with. They are back where they were, and
  the new paths still work.

## 0.1.4 - 2026-12-31

- Added `getenv`, `tcgetattr` and `tcsetattr`.
- Added the other C functions that packages on Mojo Forge declare themselves:
  `malloc` and `free`, `memcpy` and its relatives, random bytes, `stat`,
  directories, `pread` and `pwrite`, more of `stdio.h`, semaphores, thread keys
  and signal masks, `recvmsg`, `sendfile`, `signalfd`, `kevent64`,
  `posix_spawnp` with its file actions, and others.
- Functions are in modules named after their C headers. `libc.<name>` and the
  module paths of 0.1.3 still work.

## 0.1.3 - 2026-12-26

- Added the other C functions that magmalake's libraries call: paths and
  permissions, `FILE *` streams, `exec` and `posix_spawn`, resource limits and
  usage, signal masks and actions, `syscall`, `sysctlbyname`, `dlsym`,
  `getifaddrs`, CPU affinity, `strtod`, `alarm` and macOS's Mach statistics.

## 0.1.2 - 2026-12-26

- Added `writev`, `sendmsg`, `sendmmsg`, `recvmmsg`, `eventfd`,
  `timerfd_create` and `timerfd_settime`.

## 0.1.1 - 2026-12-26

- The package is Mojo source instead of a precompiled file, so it works with any
  Mojo from 1.3.0 up, and one package covers every platform. The declarations
  are the same as in 0.1.0.

## 0.1.0 - 2026-12-26

- First version: files, sockets, name lookup, epoll and kqueue, memory
  mappings, clocks, processes and threads.
