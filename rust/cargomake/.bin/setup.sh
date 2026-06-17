#!/usr/bin/env bash
# setup — verify Rust, ensure rustfmt+clippy, install cargo-make if missing,
# then fetch deps. Safe to re-run (idempotent). Standalone: self-contained.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"

command -v "$CARGO" >/dev/null 2>&1 || die "cargo not found — install rustup: https://rustup.rs (or 'brew install rustup')"

ensure_component() {
  "$CARGO" "$1" --version >/dev/null 2>&1 && return 0
  if command -v rustup >/dev/null 2>&1; then log "adding $2"; rustup component add "$2"
  else warn "$2 missing and rustup not available — install $2 manually"; fi
}
ensure_component fmt rustfmt
ensure_component clippy clippy

if ! "$CARGO" make --version >/dev/null 2>&1; then
  log "installing cargo-make (cargo install cargo-make)"
  "$CARGO" install cargo-make
fi

log "fetching dependencies"
"$CARGO" fetch

log "done — run 'cargo make test' or './.bin/test.sh'"
