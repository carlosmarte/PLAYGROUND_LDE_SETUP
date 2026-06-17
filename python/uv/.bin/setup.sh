#!/usr/bin/env bash
# setup — install uv (if missing), create the project env, and sync all deps.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

if ! command -v "$UV" >/dev/null 2>&1; then
  log "installing uv (official installer)"
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
  command -v "$UV" >/dev/null 2>&1 || die "uv still not on PATH; add \$HOME/.local/bin to PATH"
fi

log "syncing project env (.venv) incl. dev group"
"$UV" sync

log "done — run './.bin/test.sh' or 'make test'"
