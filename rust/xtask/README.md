# Rust dev setup — `xtask` variant

Same example and verbs as the [`cargo`](../cargo) baseline, but the task-runner surface is
written **in Rust itself** using the [xtask](https://github.com/matklad/cargo-xtask)
convention. This is the Rust analogue of Go's `mage` variant: build logic lives in the
project's own source tree, so there is no separate runner DSL or binary to install — just
`cargo`.

## How it works

This variant is a small cargo **workspace**:

```
xtask/
├── Cargo.toml          ← the `demo` library + bin, and [workspace] members = ["xtask"]
├── .cargo/config.toml  ← alias: cargo xtask = run --package xtask --
├── src/                ← the example library + bin
└── xtask/              ← the runner crate (std-only), one match arm per verb
    └── src/main.rs
```

The alias makes `cargo xtask <verb>` invoke the runner crate, which shells out to the
right `cargo` subcommands. Because it is plain Rust, the logic is typed, testable, and
debuggable like any other code.

## Two independent surfaces

1. **`.bin/*.sh`** — self-contained Bash scripts (call `cargo` directly). `./.bin/test.sh`.
2. **`cargo xtask <verb>`** — every verb inlined in `xtask/src/main.rs`; never shells out
   to `.bin/`. `cargo xtask test` works even if `.bin/` is deleted (and vice-versa).

Nothing extra to install — the runner builds from source on first use:

```bash
cargo xtask                # prints the verb list
cargo xtask setup test     # runner interface
./.bin/setup.sh            # equivalent script interface
./.bin/test.sh
```

## Verbs

Identical to the [top-level table](../README.md). Arg-forwarding is positional:

```bash
cargo xtask test greet -- --nocapture
```

## CI & publish

`.github/workflows/ci.yml` drives the verbs via `cargo xtask` across an MSRV / beta /
stable matrix — no runner install step. Publish uploads only the library crate
(`cargo publish --package demo`; the `xtask` helper is `publish = false`) via the same
keyless crates.io **Trusted Publishing** (OIDC) flow as the baseline. Copy the workflow to
the repo root to activate:

```bash
cp .github/workflows/ci.yml ../../.github/workflows/ci-rust-xtask.yml
```
