# Rust dev setup — `cargomake` variant

Same example and verbs as the [`cargo`](../cargo) baseline, but the task-runner surface is
a **[`Makefile.toml`](Makefile.toml)** driven by
[cargo-make](https://github.com/sagiegurari/cargo-make) — a Rust-native task runner
invoked as a cargo subcommand (`cargo make <task>`). This is the Rust-ecosystem analogue of
the Go `task`/`mage` runner variants: the runner is itself a cargo plugin.

## Two independent surfaces

1. **`.bin/*.sh`** — self-contained Bash scripts (call `cargo` directly). `./.bin/test.sh`.
2. **`Makefile.toml`** — every task inlined; never shells out to `.bin/`. `cargo make test`
   works even if `.bin/` is deleted (and vice-versa).

cargo-make is not part of the base toolchain, so `setup` installs it
(`cargo install cargo-make`); the `.bin/` surface needs only the rustup toolchain.

```bash
cargo make --list-all-steps    # list tasks
cargo make setup test          # runner interface
./.bin/setup.sh                # equivalent script interface (also installs cargo-make)
./.bin/test.sh
```

## Verbs

Identical to the [top-level table](../README.md). Arg-forwarding goes through `${@}`:

```bash
cargo make test greet
```

## CI & publish

`.github/workflows/ci.yml` installs cargo-make (via `taiki-e/install-action`) and drives
the verbs through it across an MSRV / beta / stable matrix. Publish is the same keyless
crates.io **Trusted Publishing** (OIDC) flow as the baseline. Copy the workflow to the repo
root to activate:

```bash
cp .github/workflows/ci.yml ../../.github/workflows/ci-rust-cargomake.yml
```
