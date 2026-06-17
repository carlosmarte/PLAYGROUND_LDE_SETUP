# Python local-dev + CI setup (four toolchains)

Standalone development-environment and CI scaffolding for a Python project, provided
as **four parallel, self-contained variants** — pick the one that matches your stack:

| Variant            | Manages deps with        | Builds with     | Publishes with        |
| ------------------ | ------------------------ | --------------- | --------------------- |
| [`poetry/`](poetry) | `poetry install`        | `poetry build`  | `twine` (or `poetry publish`) |
| [`uv/`](uv)         | `uv sync` / `uv pip`    | `uv build`      | `twine` (or `uv publish`)     |
| [`pip/`](pip)       | `pip` + `pip-tools`     | `python -m build` | `twine`             |
| [`pipx/`](pipx)     | `pipx`-isolated CLI tools | `pipx run build` | `pipx run twine`    |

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

## Common interface (identical verbs across all four)

| Command                | What it does                                             |
| ---------------------- | ------------------------------------------------------- |
| `doctor`               | Verify the toolchain is installed and on `PATH`         |
| `setup`                | Install the package manager + project deps from scratch |
| `install`              | Install / sync dependencies                             |
| `lint`                 | `ruff check` + format check (+ `mypy` where configured) |
| `format`               | `ruff format` + `ruff check --fix`                      |
| `test`                 | `pytest`                                                 |
| `build`                | Build sdist + wheel into `dist/`                         |
| `publish`              | Upload `dist/*` to PyPI                                  |
| `publish-test`         | Upload `dist/*` to TestPyPI                              |
| `clean`                | Remove build/test caches and artifacts                  |
| `shellrc`              | Print the shell snippet (PATH, aliases, completions)    |

Run via either interface:

```bash
cd poetry          # or uv / pip / pipx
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
documented inline in each workflow.
