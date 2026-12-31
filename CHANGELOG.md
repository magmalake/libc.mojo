# Changelog

## Unreleased

- Added `getenv`, `tcgetattr` and `tcsetattr`.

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
