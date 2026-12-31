"""C types that `std.ffi` has no name for."""

from std.ffi import c_long, c_uint, c_ulong
from std.sys.info import platform_map

comptime socklen_t = c_uint
comptime off_t = c_long
comptime nfds_t = Scalar[
    platform_map[T=DType, "nfds_t", linux=c_ulong.dtype, macos=c_uint.dtype]()
]
"""64 bits on Linux and 32 on macOS."""
comptime pthread_key_t = Scalar[
    platform_map[
        T=DType, "pthread_key_t", linux=c_uint.dtype, macos=c_ulong.dtype
    ]()
]
"""32 bits on Linux and 64 on macOS."""
comptime pthread_t = UInt64
"""An `unsigned long` on Linux. On macOS it is a pointer in C, but every Mojo
library so far declares it as this integer, and the ABI passes both alike."""
