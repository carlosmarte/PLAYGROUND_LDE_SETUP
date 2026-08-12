# demo-setuptools

Example package demonstrating the **setuptools** local-dev + CI setup.

```bash
make setup   # create .venv + editable install with dev tools
make test    # run the suite
make ext     # compile the optional C extension in place
make build   # build sdist + wheel with `python -m build`
```

Both `make <target>` and `./.bin/<target>.sh` work independently.

## Why setuptools, and what's different here

setuptools is the legacy heavyweight that modernized: metadata lives in `pyproject.toml`
(PEP 621), builds go through `python -m build`, uploads go through `twine`. The one job it
still owns outright is **compiling C/C++ extensions**.

- **`pyproject.toml`** holds every static field, plus `[tool.setuptools.packages.find]`
  for src-layout discovery — the declarative replacement for `find_packages()`.
- **`setup.py`** survives for exactly one reason: `ext_modules`. There is no declarative
  equivalent, so the C extension is declared there and nowhere else.
- **The extension is opt-in.** `DEMO_BUILD_EXT=1` turns it on; without it a clean checkout
  needs no compiler and every verb still passes. `Extension(..., optional=True)` means even
  an opted-in build degrades to pure Python if the compile fails.
- **`demo_setuptools.greet()`** uses the C accelerator when it imported, and the pure-Python
  fallback otherwise — check with `demo_setuptools.HAS_C_EXTENSION`.

```bash
make ext                          # build in place -> HAS_C_EXTENSION True
DEMO_BUILD_EXT=1 make build       # wheel carries the compiled module (platform tag)
make build                        # pure-Python wheel (py3-none-any)
```

Prerequisites for the extension: a C compiler and the Python headers —
`xcode-select --install` on macOS, `apt install build-essential python3-dev` on
Debian/Ubuntu. `make doctor` checks for both and warns rather than failing.

Shipping compiled wheels for real means one wheel per platform/interpreter; the CI template
points at [cibuildwheel](https://cibuildwheel.pypa.io/) for that.
