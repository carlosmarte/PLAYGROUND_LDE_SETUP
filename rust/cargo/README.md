# Rust dev setup — `cargo` variant (baseline)

The plain baseline: the standard `cargo` toolchain driven by a portable **Makefile**.
Green with **only a rustup install** — `rustfmt` and `clippy` ship with rustup's default
profile, so no extra tooling is required.

## Two independent surfaces

Both drive the same [canonical verbs](../README.md); neither depends on the other:

1. **`.bin/*.sh`** — self-contained Bash scripts. Run any one directly, e.g. `./.bin/test.sh`.
2. **`Makefile`** — every recipe inlined; never shells out to `.bin/`. So `make test`
   works even if `.bin/` is deleted (and vice-versa).

```bash
make help                 # list targets
make setup test           # runner interface
./.bin/setup.sh           # equivalent script interface
./.bin/test.sh
```

## Verbs

| Command   | What it does                                                          |
| --------- | -------------------------------------------------------------------- |
| `doctor`  | Verify cargo / rustc / rustfmt / clippy are installed and on `PATH`  |
| `setup`   | Ensure rustfmt+clippy, then `cargo fetch` (idempotent)               |
| `install` | `cargo fetch --locked` (exact, reproducible against `Cargo.lock`)    |
| `lint`    | `cargo fmt --check` + `cargo clippy -D warnings`; read-only          |
| `format`  | `cargo fmt --all`; mutating                                          |
| `test`    | `cargo test` (extra args forwarded)                                  |
| `build`   | `cargo build --release`, copied to `dist/demo`                       |
| `publish` | `cargo publish --dry-run` (non-destructive) + the release procedure  |
| `clean`   | Remove `dist/` + `cargo clean` (registry cache kept)                 |
| `shellrc` | Print the shell snippet (PATH, aliases, completions)                 |

## Publish

Unlike Go, Rust has a real registry. `publish` locally only **dry-runs**
(`cargo publish --dry-run` packages and verifies but never uploads). The real upload
happens in CI on a version tag, keyless via crates.io **Trusted Publishing** (OIDC) — no
token in the repo. See [`.github/workflows/ci.yml`](.github/workflows/ci.yml) for the
OIDC flow plus the commented `CARGO_REGISTRY_TOKEN` fallback.

## CI

`.github/workflows/ci.yml` tests across an MSRV / beta / stable matrix on every push/PR.
GitHub discovers workflows only at the repo root, so copy it up when adopting:

```bash
mkdir -p ../../.github/workflows
cp .github/workflows/ci.yml ../../.github/workflows/ci-rust-cargo.yml
```
