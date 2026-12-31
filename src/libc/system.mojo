"""The machine and its settings: unistd.h, sys/utsname.h, sys/auxv.h and
sys/sysctl.h."""

from std.ffi import c_int, external_call

# Defined where they were first released: see tests/layout.sh.
from .process import getauxval, gethostname  # noqa: unused-import
from .process import sysconf, sysctlbyname  # noqa: unused-import


@inline(.always)
def uname[T: AnyType, //](name: MutPointer[T, _]) -> c_int:
    """`uname(2)`. `name` is a `struct utsname`: 6 fields of 65 bytes on Linux,
    and 5 of 256 on macOS."""
    return external_call["uname", c_int](name)
