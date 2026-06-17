# Rust dev setup — `just` variant

Same example and verbs as the [`cargo`](../cargo) baseline, but the task-runner surface
is a **[`Justfile`](Justfile)** (the [just](https://github.com/casey/just) command runner)
instead of a Makefile. `just` is a popular, ergonomic runner in the Rust community:
`just --list`, no `.PHONY` boilerplate, recipe parameters for arg-forwarding.

## Two independent surfaces

1. **`.bin/*.sh`** — self-contained Bash scripts (call `cargo` directly). `./.bin/test.sh`.
2. **`Justfile`** — every recipe inlined; never shells out to `.bin/`. `just test` works
   even if `.bin/` is deleted (and vice-versa).

`just` is not part of the base toolchain, so `setup` installs it (`cargo install just`);
the `.bin/` surface needs only the rustup toolchain.

```bash
just --list               # list recipes
just setup test           # runner interface
./.bin/setup.sh           # equivalent script interface (also installs just)
./.bin/test.sh
```

## Verbs

Identical to the [top-level table](../README.md). Arg-forwarding uses a recipe parameter:

```bash
just test greet -- --nocapture
```

## CI & publish

`.github/workflows/ci.yml` installs `just` (via `taiki-e/install-action`) and drives the
verbs through it across an MSRV / beta / stable matrix. Publish is the same keyless
crates.io **Trusted Publishing** (OIDC) flow as the baseline. Copy the workflow to the
repo root to activate:

```bash
cp .github/workflows/ci.yml ../../.github/workflows/ci-rust-just.yml
```
