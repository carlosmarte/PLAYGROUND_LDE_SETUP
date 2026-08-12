"""Tiny example package for the setuptools setup."""

__version__ = "0.1.0"

try:
    # Built only when DEMO_BUILD_EXT=1 was set at install/build time (see setup.py).
    from ._speedups import greet_c as _greet_c
except ImportError:  # pragma: no cover - depends on how the package was built
    _greet_c = None

HAS_C_EXTENSION = _greet_c is not None


def greet(name: str = "world") -> str:
    """Return a friendly greeting, via the C accelerator when it is available."""
    if _greet_c is not None:
        return _greet_c(name)
    return f"Hello, {name}!"
