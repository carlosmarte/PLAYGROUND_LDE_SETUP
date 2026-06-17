# Rust local-dev + CI setup (four variants)

Standalone development-environment and CI scaffolding for a Rust project, provided as
**four parallel, self-contained variants**. Rust has a single dependency manager (Cargo),
so — like the Go set — the variants differ along the **task-runner axis** rather than the
package-manager axis. Pick the one that matches your stack:

| Variant                    | Task-runner surface     | Notable                                                        |
| -------------------------- | ----------------------- | -------------------------------------------------------------- |
| [`cargo/`](cargo)          | `Makefile`              | Baseline — green with **only a rustup install** (fmt+clippy ship with it) |
| [`just/`](just)            | `Justfile` (just)       | Ergonomic community runner; `just --list`, recipe params       |
| [`cargomake/`](cargomake)  | `Makefile.toml` (cargo-make) | Rust-native runner invoked as a cargo subcommand (`cargo make`) |
| [`xtask/`](xtask)          | `cargo xtask` (Rust)    | Runner-idiom: build logic written in Rust itself, no DSL       |

Each variant is a complete, copy-pasteable directory. Nothing is shared between them, so
you can lift a single folder into your own repo and delete the rest. `cargo` is the plain
baseline; `just` and `cargomake` swap the runner for a third-party tool; `xtask` writes the
runner in Rust (the analogue of `mage` in the Go set).

## The "standalone" contract

Inside every variant there are **two independent ways to drive the same workflow**, and
neither depends on the other:

1. **`.bin/*.sh`** — plain Bash scripts. Each is fully self-contained: it sets its own
   strict-mode flags and helpers, locates its own root, and requires no other file in the
   repo. Each calls `cargo` directly. Run any one directly, e.g. `./.bin/test.sh`.
2. **The task runner** — `Makefile` (cargo), `Justfile` (just), `Makefile.toml`
   (cargomake), or `cargo xtask` (xtask). Every recipe is inlined; the runner never shells
   out to `.bin/`, so `make test` / `just test` / `cargo make test` / `cargo xtask test`
   works even if `.bin/` is deleted (and vice-versa).

This intentional duplication is the point: a contributor with only the runner, only the
scripts, or only the CI runner can build/lint/test without the others.

## Common interface (identical verbs across all four)

| Command   | What it does                                                              |
| --------- | ------------------------------------------------------------------------ |
| `doctor`  | Verify cargo/rustc (+ rustfmt/clippy + the variant's runner) are on `PATH` |
| `setup`   | Ensure rustfmt+clippy, `cargo fetch` (+ install the variant's runner)     |
| `install` | `cargo fetch --locked` (exact, reproducible against `Cargo.lock`)        |
| `lint`    | `cargo fmt --check` + `cargo clippy -D warnings`; read-only              |
| `format`  | `cargo fmt --all`; mutating                                             |
| `test`    | `cargo test` (extra args forwarded)                                     |
| `build`   | `cargo build --release`, copied to `dist/demo`                          |
| `publish` | `cargo publish --dry-run` (non-destructive) + print the release procedure |
| `clean`   | Remove `dist/` + `cargo clean` (registry cache kept)                    |
| `shellrc` | Print the shell snippet (PATH, aliases, completions)                    |

Run via either interface:

```bash
cd cargo                 # or just / cargomake / xtask
make help                # (cargo)  |  just --list  |  cargo make --list-all-steps  |  cargo xtask
make setup test          # runner interface
./.bin/setup.sh          # equivalent script interface
./.bin/test.sh
```

### Why `publish` only dry-runs locally

Unlike Go (which has no central registry), Rust publishes to **crates.io**. Running a real
upload from a dev machine is the wrong default, so the local `publish` verb runs
`cargo publish --dry-run` (it packages and verifies the crate but never uploads) and prints
the actual release procedure. The real upload happens in CI on a version tag, keyless via
crates.io **Trusted Publishing** (OIDC) — no long-lived token in the repo or CI secrets.
Each CI template also documents a `CARGO_REGISTRY_TOKEN` fallback (read from the
environment) for orgs that can't use OIDC yet.

### Why the example is dependency-free

The example is a tiny library (`greet`) plus a one-file CLI (`src/main.rs`) with **no
third-party crates**, so every variant is green out of the box with no network round-trip.
The standard test harness runs two unit tests plus one integration test. The `xtask` runner
is likewise std-only. Add dependencies and enable target caching in CI for a real project.

## Shell integration

`make shellrc` / `just shellrc` / `cargo make shellrc` / `cargo xtask shellrc` (or
`./.bin/shellrc.sh`) prints a block tuned to the variant — a `PATH` fix for
`$HOME/.cargo/bin` (where `cargo install` and the rustup shims live), productivity aliases,
and tab-completion wiring for `rustup` and the variant's runner. Append it to your rc file:

```bash
cd cargo && ./.bin/shellrc.sh >> ~/.zshrc
```

## CI

Each variant ships `.github/workflows/ci.yml`. Because GitHub Actions only discovers
workflows under the **repository root** `.github/workflows/`, copy the one you want up to
the root when adopting a variant:

```bash
mkdir -p ../../.github/workflows
cp cargo/.github/workflows/ci.yml ../../.github/workflows/ci-rust-cargo.yml
```

Each workflow tests across a Rust matrix (`1.74.0` MSRV / `beta` / `stable`) on every
push/PR and runs the same verbs you run locally. The tag-gated `publish` job is keyless
(crates.io Trusted Publishing via OIDC, no stored registry token).

## Verified

The `cargo` and `xtask` variants were exercised end-to-end through **both** surfaces
(`doctor → setup → install → lint → test → build → publish → clean`, runner and `.bin/`) on
Rust 1.92 / GNU Make 3.81. The `just` and `cargomake` variants require their runner
installed (`setup` does this via `cargo install`); their `.bin/` surface runs with only the
rustup toolchain.
