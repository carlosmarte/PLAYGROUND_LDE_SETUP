# Python local-dev + CI setup (nine toolchains)

Standalone development-environment and CI scaffolding for a Python project, provided as
**nine parallel, self-contained variants** — pick the one that matches your stack.

Every variant is PEP 621: metadata lives in `pyproject.toml`, and neither `setup.py`
boilerplate nor `requirements.txt` is the source of truth anywhere.

### All-in-one managers — environment + dependencies + build + publish

| Variant | Manages deps with | Builds with | Publishes with | Reach for it when |
| ------- | ----------------- | ----------- | -------------- | ----------------- |
| [`uv/`](uv) | `uv sync` (`uv.lock`) | `uv build` | `twine` (or `uv publish`) | Speed is the point: CI, Docker rebuilds, fast iteration. Also manages interpreters. |
| [`poetry/`](poetry) | `poetry install` (`poetry.lock`) | `poetry build` | `twine` (or `poetry publish`) | Mature and battle-tested; the safe default for an existing project. |
| [`hatch/`](hatch) | `hatch env create` | `hatch build` | `hatch publish` | Matrix testing across interpreters, version bumping, custom build hooks. |

### Standalone builders, versioners & publishers — one job each, composed

| Variant | Focus | Builds with | Publishes with | Reach for it when |
| ------- | ----- | ----------- | -------------- | ----------------- |
| [`setuptools/`](setuptools) | Build backend | `python -m build` | `twine` | You compile C/C++ extensions (`ext_modules` has no declarative equivalent). |
| [`flit/`](flit) | Minimalist build + publish | `flit build` | `flit publish` | Pure-Python package, zero configuration, version read from the module. |
| [`twine/`](twine) | Secure uploading | `python -m build` | `twine upload` | You want build and upload strictly separated, with `check --strict` in between. |
| [`semantic-release/`](semantic-release) | Automated versioning | `python -m build` | `twine` + GitHub releases | Conventional Commits decide the version; CI releases without a human picking a number. |

### Base installers

| Variant | Focus | Reach for it when |
| ------- | ----- | ----------------- |
| [`pip/`](pip) | `pip` + `pip-tools` | Plain stdlib venv workflow with a compiled `requirements.txt` lock. |
| [`pipx/`](pipx) | Isolated CLI tools | The project *is* a command-line app, or you install the other tools on this list. |

Each variant is a complete, copy-pasteable directory. Nothing is shared between them, so
you can lift a single folder into your own repo and delete the rest.

## The "standalone" contract

Inside every variant there are **two independent ways to drive the same workflow**, and
neither depends on the other:

1. **`.bin/*.sh`** — plain Bash scripts. Each script is fully self-contained: it sets its
   own strict-mode flags and helpers and requires no other file in the repo. Run any one
   directly, e.g. `./.bin/test.sh`.
2. **`Makefile`** — every recipe is inlined. The Makefile never shells out to `.bin/`, so
   `make test` works even if `.bin/` is deleted (and vice-versa).

This intentional duplication is the point: a contributor with only `make`, or only the
scripts, or only the CI runner, can build/lint/test/publish without the others.

## Common interface (identical verbs across all nine)

| Command | What it does |
| ------- | ------------ |
| `doctor` | Verify the toolchain is installed and on `PATH` |
| `setup` | Install the package manager + project deps from scratch |
| `install` | Install / sync dependencies |
| `lint` | `ruff check` + format check (+ `mypy` where configured) |
| `format` | `ruff format` + `ruff check --fix` |
| `test` | `pytest` |
| `build` | Build sdist + wheel into `dist/` |
| `publish` | Upload `dist/*` to PyPI |
| `publish-test` | Upload `dist/*` to TestPyPI |
| `clean` | Remove build/test caches and artifacts |
| `shellrc` | Print the shell snippet (PATH, aliases, completions) |
| `env` | Print / export the registry + proxy + TLS environment (`LDE_*` knobs) — script only, since it must be `source`d |

Each toolchain then adds the verbs that only make sense for it — the vocabulary above
stays identical everywhere, so muscle memory transfers:

| Extra verb | Variant | What it does |
| ---------- | ------- | ------------ |
| `lock` | `pip` | `pip-compile` the pinned `requirements.txt` |
| `matrix` | `hatch` | Run the suite on every interpreter in the matrix |
| `version` | `hatch` | Show or bump the project version |
| `ext` | `setuptools` | Compile the optional C extension in place |
| `check` | `twine` | `twine check --strict dist/*` before anything is uploaded |
| `version` / `dry-run` | `semantic-release` | Print the next version / rehearse a release |
| `changelog` / `release` | `semantic-release` | Regenerate `CHANGELOG.md` / perform the release |
| `vcs-publish` | `semantic-release` | Attach `dist/*` to the GitHub release |

Run via either interface:

```bash
cd poetry          # or uv / hatch / setuptools / flit / twine / semantic-release / pip / pipx
make help          # list targets
make setup test    # Makefile interface
./.bin/setup.sh    # equivalent script interface
./.bin/test.sh
```

## Shell integration

`make shellrc` (or `./.bin/shellrc.sh`) prints a block tuned to the chosen toolchain —
`PATH` fixes for `~/.local/bin` + `~/.cargo/bin`, productivity aliases, and tab-completion
wiring. Append it to your `~/.zshrc` / `~/.bashrc`:

```bash
cd uv && ./.bin/shellrc.sh >> ~/.zshrc
```

## Registry, proxy and TLS

`./.bin/env.sh` maps one set of portable `LDE_*` knobs onto whatever each toolchain calls
them (`UV_*`, `POETRY_*`, `PIP_*`, `HATCH_INDEX_*`, `FLIT_*`, `TWINE_*`). Execute it to see
the resolved values, source it to apply them:

```bash
LDE_REGISTRY_URL=https://pypi.example.com/simple/ source ./.bin/env.sh
```

Nothing secret lives in these files: tokens come from your keychain, `~/.pypirc`, or the
environment.

## CI

Each variant ships `.github/workflows/ci.yml`. Because GitHub Actions only discovers
workflows under the **repository root** `.github/workflows/`, copy the one you want up to
the root when adopting a variant:

```bash
mkdir -p ../../.github/workflows
cp uv/.github/workflows/ci.yml ../../.github/workflows/ci-uv.yml
```

Publishing in CI uses [PyPI Trusted Publishing (OIDC)](https://docs.pypi.org/trusted-publishers/)
on tag pushes — no long-lived `PYPI_API_TOKEN` secret required. A token-based fallback is
documented inline in each workflow. Two variants differ deliberately:

- **`setuptools/`** adds a compiled-extension job (Linux + macOS) that asserts the C
  accelerator actually loaded, and points at `cibuildwheel` for real per-platform wheels.
- **`semantic-release/`** releases from `main` instead of from a tag — the commits decide
  the version, so there is no tag to push by hand.
