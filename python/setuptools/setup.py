"""setuptools shim — all metadata lives in pyproject.toml (PEP 621).

The only thing left here is the *optional* C extension: `ext_modules` still has no
declarative `pyproject.toml` equivalent, and compiled extensions are the reason to
pick setuptools over a pure-Python backend in the first place.

The extension is opt-in so a clean checkout stays green without a compiler:

    DEMO_BUILD_EXT=1 make ext        # build it in place for local development
    DEMO_BUILD_EXT=1 make build      # ship a wheel that contains it

`optional=True` means that even with DEMO_BUILD_EXT=1, a compiler failure degrades to
the pure-Python implementation in demo_setuptools/__init__.py instead of failing the build.
"""

import os

from setuptools import Extension, setup

ext_modules = []
if os.environ.get("DEMO_BUILD_EXT", "").lower() in {"1", "true", "yes", "on"}:
    ext_modules.append(
        Extension(
            "demo_setuptools._speedups",
            sources=["src/demo_setuptools/_speedups.c"],
            optional=True,
        )
    )

setup(ext_modules=ext_modules)
