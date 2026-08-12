# Pattern 02 — Canonical verb interface

## Intent

Define one fixed, small **verb vocabulary** that every variant, every interface, and every
language implements identically. The verbs are the stable public API; the toolchain-specific
commands behind them are swappable implementation details.

## Problem

Every project invents its own task names (`make ci`, `npm run validate`, `cargo xtask
check-all`, `./build.sh release`). Contributors must relearn the vocabulary per repo and per
language, and CI configs hard-code idiosyncratic names. There is no contract.

## Solution

Adopt this canonical verb set. Each verb has a **contract** (what it guarantees), and a
per-toolchain **mapping** (how it's implemented).

| Verb | Contract — what callers can rely on | Idempotent? |
|------|-------------------------------------|-------------|
| `doctor` | Assert the toolchain exists and is on `PATH`; explain how to fix it if not. Non-mutating. | yes |
| `setup` | Bring a clean checkout to a working state **from zero** (install the tool if missing, create env, install deps). | yes |
| `install` | Sync dependencies to the lockfile. Assumes the tool exists. | yes |
| `lint` | Static checks only; **read-only**, non-zero exit on problems. | yes |
| `format` | Rewrite sources to canonical style; **mutating**. | yes |
| `test` | Run the test suite; forward extra args. Non-zero exit on failure. | yes |
| `build` | Produce distributable artifacts into a known dir (`dist/`, `target/`, …). | yes |
| `publish` | Upload built artifacts to a registry. Reads creds from env/keychain/OIDC. | no |
| `clean` | Remove build artifacts and tool caches. | yes |
| `shellrc` | **Print** shell config (PATH/aliases/completions) to stdout. Non-mutating. | yes |

Optional verbs appear only where meaningful (e.g. `lock` for lockfile-compilation
toolchains like pip-tools).

### Conventions

- **`setup` is from-zero; `install` assumes the tool.** `setup` may install the package
  manager itself; `install` just syncs deps. Keeping them separate lets CI cache the tool.
- **`lint` is read-only, `format` mutates.** Never let `lint` rewrite files — CI runs
  `lint` and must not produce a dirty tree. `lint` typically includes a *format check*.
- **`build` depends on `clean`** so artifacts are never stale (`build: clean` in the runner;
  `rm -rf dist && …` in the script).
- **`publish` depends on `build`** and runs an integrity check before upload.
- **Args forwarding** for `test` (and similar): scripts use `"$@"`, runners use an `ARGS`
  variable — `make test ARGS="-k smoke"` ≡ `./.bin/test.sh -k smoke`.

## Cross-ecosystem mapping table

The same verbs, mapped to real commands. Fill one column per toolchain you support.

| Verb | poetry | uv | pip(+tools) | pipx | Node/pnpm | Rust/cargo | Go |
|------|--------|----|-----|------|-----------|-----------|----|
| `doctor` | `command -v poetry` | `command -v uv` | `python -m pip --version` | `pipx --version` | `command -v pnpm` | `cargo --version` | `go version` |
| `setup` | install poetry → `poetry install` | install uv → `uv sync` | `venv` → `pip install -e .[dev]` | install pipx → `pipx install -e .` + inject | `corepack enable` → `pnpm install` | `rustup` → `cargo fetch` | `go mod download` |
| `install` | `poetry install --sync` | `uv sync` | `pip-sync` / `pip install -e .[dev]` | `pipx install --force -e .` | `pnpm install --frozen-lockfile` | `cargo fetch` | `go mod download` |
| `lint` | `ruff check` + fmt-check | `ruff check` + fmt-check | `ruff check` + fmt-check | `ruff check` | `eslint .` + `prettier --check` | `cargo clippy` + `cargo fmt --check` | `go vet` / `golangci-lint run` |
| `format` | `ruff format` | `ruff format` | `ruff format` | `ruff format` | `prettier --write` | `cargo fmt` | `gofmt -w` / `goimports` |
| `test` | `pytest` | `uv run pytest` | `pytest` | `pytest` (injected) | `vitest` / `jest` | `cargo test` | `go test ./...` |
| `build` | `poetry build` | `uv build` | `python -m build` | `pipx run build` | `pnpm build` / `tsc` | `cargo build --release` | `go build ./...` |
| `publish` | `twine upload` | `uvx twine upload` | `twine upload` | `pipx run twine upload` | `pnpm publish` | `cargo publish` | (tag + `goreleaser`) |
| `clean` | `rm -rf dist …` | `rm -rf dist …` | `rm -rf dist …` (keep venv) | `rm -rf dist …` (keep apps) | `rm -rf dist node_modules/.cache` | `cargo clean` | `go clean -cache` |
| `shellrc` | `poetry completions $sh` | `uv generate-shell-completion $sh` | `pip completion --$sh` | `register-python-argcomplete pipx` | `pnpm completion $sh` | `rustup completions $sh` | — |

> When a verb is genuinely N/A for a toolchain (e.g. Go has no registry `publish`), keep the
> verb present but make it print a clear "not applicable for this toolchain — see X" message
> rather than omitting it. A predictable surface beats a minimal one.

### Single-purpose toolchains map too

A toolchain that only covers part of the lifecycle still implements the whole vocabulary —
it just borrows a neighbour for the verbs outside its remit. That borrowing is the honest
signal: it tells the reader exactly where the tool's responsibility ends.

| Verb | hatch | setuptools | flit | twine | python-semantic-release |
|------|-------|------------|------|-------|-------------------------|
| `doctor` | `hatch --version` | `python -c 'import setuptools'` + `cc` | `flit --version` | `twine --version` + creds | `semantic-release --version` + git repo |
| `setup` | install hatch → `hatch env create` | `venv` → `pip install -e .[dev]` | install flit → `flit install --symlink` | `venv` → `pip install -e .[dev]` | `venv` → `pip install -e .[dev]` |
| `install` | `hatch env create` | `pip install -e .[dev]` | `flit install --symlink --deps develop` | `pip install -e .[dev]` | `pip install -e .[dev]` |
| `lint` | `hatch fmt --check` | `ruff check` + fmt-check | `ruff check` + fmt-check | `ruff check` + fmt-check | `ruff check` + fmt-check |
| `test` | `hatch test` | `pytest` | `pytest` | `pytest` | `pytest` |
| `build` | `hatch build` | `python -m build` | `flit build` | `python -m build` *(borrowed)* | `python -m build` |
| `publish` | `hatch publish` | `twine upload` *(borrowed)* | `flit publish` | `twine upload` | `twine upload` *(borrowed)* |
| `shellrc` | `_HATCH_COMPLETE=$sh_source hatch` | `pip completion --$sh` | — *(ships none)* | `pip completion --$sh` | `_SEMANTIC_RELEASE_COMPLETE=$sh_source semantic-release` |

Where a toolchain has a capability the others lack, add a verb for it rather than bending an
existing one — `matrix`/`version` (hatch), `ext` (setuptools), `check` (twine),
`version`/`dry-run`/`release`/`changelog`/`vcs-publish` (semantic-release), `lock` (pip-tools).
Note that `publish` keeps its contract everywhere — *upload to a package index* — which is
why semantic-release's own `publish` command (it uploads to **GitHub releases**) is exposed
as `vcs-publish` instead of being allowed to redefine the shared verb.

## Reference

- `../../pip/Makefile` shows the optional `lock` verb (pip-tools `pip-compile`).
- `../../setuptools/.bin/ext.sh` shows a verb that exists for exactly one toolchain.
- `../../semantic-release/Makefile` shows a toolchain whose extra verbs (`version`,
  `dry-run`, `release`) carry most of its value, while the core verbs stay unchanged.
- All nine variants expose the identical core verb set despite very different tooling.
