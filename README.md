# libc.mojo

[![Used by](https://mojourney.dev/badge/magmalake/libc.mojo/used-by.svg)](https://mojourney.dev/repos/magmalake/libc.mojo#used-by)

C library functions for Mojo, each declared once, so that packages which call
the same C functions can be used in one program.

Mojo accepts one signature per C symbol in a program. If one library declares
`send` with a pointer and another with an `Int` address, a program that uses
both doesn't build:

```
error: existing function with conflicting signature
```

Mojo's compiler team treats this as
[correct](https://github.com/modular/modular/issues/7506), so the libraries
have to agree. This package is one place for them to do it.

```mojo
import libc

def main() raises:
    var message = String("hello\n")
    _ = libc.write(1, message.as_bytes().unsafe_ptr(), 6)
```

The functions take the C arguments and return the C result. There is no error
handling, and there are no struct definitions: pass a pointer to any buffer of
the right size.

## Install

`libc` is on [Mojo Forge](https://forge.mojolang.org) as Mojo source, for any Mojo from 1.3.0 up:

```sh
pixi init app -c conda-forge -c https://conda.modular.com/max -c https://forge.mojolang.org && cd app
pixi add "mojo-compiler==1.3.0" "https://forge.mojolang.org::libc"
```

The `modular-community` channel has an unrelated, older package that is also
called `libc`. If your project uses that channel, list
`https://forge.mojolang.org` before it, or pixi won't find this one.

## How a declaration is chosen

1. **The standard library's**, if it has one. `tests/test_std.mojo` builds a
   program with both, on Linux and macOS.
2. **Otherwise the C header's.** An address is a pointer, never an `Int`. One
   that callers pass as NULL is an `Optional`. A variadic function such as
   `ioctl` says so with `num_fixed_args`.

A released declaration never changes; new ones are only added.

## Matching it without depending on it

A library can also copy these declarations. With Mojo 1.3.0, this is what makes
two of them clash, and what doesn't:

| Differs in | Result |
|---|---|
| A pointer and an `Int` address | clash |
| A pointer and an `Optional` pointer | clash |
| Variadic or not, or the number of fixed arguments | clash |
| Returning nothing and returning an integer | clash |
| Attributes, which the standard library gives `free` | clash |
| What a pointer points to, or its origin | fine |
| `Int32` and `UInt32` | fine |
| `Int`, `UInt` and `Int64` | fine on 64-bit platforms |
| Returning `NoneType` and `Never` | fine |

## What it can't do

- It helps only the libraries that use it or match it.
- `waitpid`'s status, and the attributes of `pthread_mutex_init` and
  `pthread_cond_init`, can't be NULL, because the standard library declares
  them as plain pointers.
- The bare `external_call["free", NoneType](p)` clashes with `libc.free`, and
  with the standard library's `input` and `std.subprocess`.
- It covers what several Mojo libraries already share, not all of libc.

The package is Mojo source, so it works with any Mojo from 1.3.0 up, on Linux
(x86-64 and arm64) and macOS (arm64). It is tested with Mojo 1.3.0.
