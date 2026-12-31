"""Numbers: math.h.

The C library's results, for code that has to match C exactly. `std.math` has
Mojo's own, which work on vectors.
"""

from std.ffi import external_call


@inline(.always)
def exp(x: Float64) -> Float64:
    return external_call["exp", Float64](x)


@inline(.always)
def pow(x: Float64, y: Float64) -> Float64:
    return external_call["pow", Float64](x, y)


@inline(.always)
def fmod(x: Float64, y: Float64) -> Float64:
    return external_call["fmod", Float64](x, y)
