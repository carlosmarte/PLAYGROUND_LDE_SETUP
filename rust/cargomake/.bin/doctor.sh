#!/usr/bin/env bash
# doctor — verify the Rust toolchain + the cargo-make runner are installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

rc=0
command -v "$CARGO" >/dev/null 2>&1 && log "cargo: $("$CARGO" --version 2>&1)" || { warn "cargo not found — install rustup: https://rustup.rs (or 'brew install rustup')"; rc=1; }
command -v rustc >/dev/null 2>&1 && log "rustc: $(rustc --version 2>&1)" || { warn "rustc not found — install rustup: https://rustup.rs"; rc=1; }
"$CARGO" fmt --version    >/dev/null 2>&1 && log "rustfmt: $("$CARGO" fmt --version 2>&1)"    || warn "rustfmt not found — run: rustup component add rustfmt"
"$CARGO" clippy --version >/dev/null 2>&1 && log "clippy: $("$CARGO" clippy --version 2>&1)" || warn "clippy not found — run: rustup component add clippy"
"$CARGO" make --version >/dev/null 2>&1 && log "cargo-make: $("$CARGO" make --version 2>&1)" || warn "cargo-make not found — run ./.bin/setup.sh (or: cargo install cargo-make)"

bin="$HOME/.cargo/bin"
log "cargo install dir: $bin"
case ":$PATH:" in *":$bin:"*) : ;; *) warn "$bin is not on PATH (cargo install / rustup drop tools there)";; esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
