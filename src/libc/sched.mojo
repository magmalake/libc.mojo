"""Scheduling: sched.h."""

# Defined where they were first released: see tests/layout.sh.
from .process import sched_getaffinity, sched_setaffinity  # noqa: unused-import
from .pthread import sched_yield  # noqa: unused-import
